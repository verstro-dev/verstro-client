import unittest

from rel002_android_snapshot import (
    SERVICE_HEADER, network_snapshot, service_components, service_dump_snapshot,
    network_dump_snapshot, package_dump_snapshot, default_network_dump_snapshot,
)


# C8 observed component: the query "com.follow.clash" also matches its class.
TEST_SERVICE = (
    '  * ServiceRecord{e25c197 u0 '
    'com.verstro.app.dev/com.follow.clash.service.RemoteService}\n'
)
NETWORKS = (
    '  NetworkAgentInfo{network{101} handle{437197393933} '
    'ni{MOBILE[NR] CONNECTED extra: ims} Score(45) private-address-canary\n'
    '  NetworkAgentInfo{network{103} handle{445787328525} '
    'ni{WIFI CONNECTED extra: } Score(60) private-address-canary\n'
)


class AndroidSnapshotTests(unittest.TestCase):
    def test_explicit_system_default_is_joined_without_guessing_from_connected_networks(self):
        text = 'Active default network: 103\n' + NETWORKS
        result = default_network_dump_snapshot(text, '', 0)
        self.assertEqual(result, {'system_default': {'network_id': 103, 'transport': 'WIFI',
                                                    'state': 'CONNECTED', 'owner_uid': None},
                                  'networks': network_snapshot(NETWORKS)})
        self.assertNotIn('canary', str(result))

    def test_unknown_ambiguous_disconnected_or_vpn_default_is_rejected(self):
        for header, networks in [('', NETWORKS), ('Active default network: none\n', NETWORKS),
                                 ('Active default network: 999\n', NETWORKS),
                                 ('Active default network: 103\nActive default network: 101\n', NETWORKS),
                                 ('Active default network: 103 private\n', NETWORKS),
                                 ('Active default network: 103\n', NETWORKS.replace('ni{WIFI CONNECTED', 'ni{WIFI DISCONNECTED')),
                                 ('Active default network: 103\n', NETWORKS.replace('ni{WIFI', 'ni{VPN'))]:
            with self.subTest(header=header), self.assertRaises(ValueError):
                default_network_dump_snapshot(header + networks, '', 0)
        for err, code in [('failure', 0), ('', 1)]:
            with self.assertRaises(ValueError):
                default_network_dump_snapshot('Active default network: 103\n' + NETWORKS, err, code)

    def test_network_command_failure_and_malformed_vpn_cannot_be_filtered_out(self):
        self.assertEqual(len(network_dump_snapshot('header\n' + NETWORKS, '', 0)), 2)
        for stdout, stderr, code in [(NETWORKS, 'query failed', 0),
                                     (NETWORKS, '', 1),
                                     ('Permission Denial\n' + NETWORKS, '', 0),
                                     (NETWORKS + 'NetworkAgentInfo{broken VPN}\n', '', 0),
                                     ('', '', 0)]:
            with self.subTest(stdout=stdout, stderr=stderr, code=code), self.assertRaises(ValueError):
                network_dump_snapshot(stdout, stderr, code)

    def test_fixed_package_metadata_only_is_projected(self):
        text = ('Package [com.verstro.app.dev] (abc):\n userId=12345\n'
                ' versionCode=22800 minSdk=24 targetSdk=36\n versionName=1.4.21\n'
                ' private-canary-not-exported\n')
        self.assertEqual(package_dump_snapshot(text, '', 0),
                         {'uid': 12345, 'version_code': 22800, 'version_name': '1.4.21'})
        for changed in [text.replace('com.verstro.app.dev', 'com.verstro.app'),
                        text + ' userId=56789\n', text.replace('versionCode=', 'missing=')]:
            with self.subTest(changed=changed), self.assertRaises(ValueError):
                package_dump_snapshot(changed, '', 0)

    def test_only_explicit_successful_empty_dump_can_mean_zero(self):
        self.assertEqual(service_dump_snapshot(SERVICE_HEADER + '\n  (nothing)\n', '', 0), {
            'com.verstro.app': [], 'com.verstro.app.dev': [], 'com.follow.clash': [],
        })
        for stdout, stderr, code in [
            ('', '', 0), ('Permission Denial', '', 0),
            (SERVICE_HEADER + '\n', '', 0),
            (SERVICE_HEADER + '\n  (nothing)\n', 'dump timeout', 0),
            (SERVICE_HEADER + '\n  (nothing)\n', '', 1),
        ]:
            with self.subTest(stdout=stdout, stderr=stderr, code=code), self.assertRaises(ValueError):
                service_dump_snapshot(stdout, stderr, code)

    def test_full_dump_projects_only_service_owner_and_rejects_partial_failure(self):
        full = SERVICE_HEADER + '\n  User 0 active services:\n' + TEST_SERVICE
        full += '    unrelated-secret-canary-binding\n'
        projected = service_dump_snapshot(full, '', 0)
        self.assertEqual(projected['com.follow.clash'], [])
        self.assertEqual(projected['com.verstro.app.dev'], ['com.follow.clash.service.RemoteService'])
        self.assertNotIn('canary', str(projected))
        for bad in [full + 'Error dumping service\n', full.replace(SERVICE_HEADER, 'other'),
                    SERVICE_HEADER + '\nunknown empty format\n']:
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                service_dump_snapshot(bad, '', 0)

    def test_actual_c8_substring_query_is_not_flclash_or_formal_verstro(self):
        self.assertEqual(service_components(TEST_SERVICE, 'com.follow.clash'), [])
        self.assertEqual(service_components(TEST_SERVICE, 'com.verstro.app'), [])
        self.assertEqual(
            service_components(TEST_SERVICE, 'com.verstro.app.dev'),
            ['com.follow.clash.service.RemoteService'],
        )

    def test_service_ownership_is_exact_even_with_same_class_or_prefix(self):
        text = TEST_SERVICE + (
            '* ServiceRecord{abc u0 com.follow.clash/.service.RemoteService}\n'
            '* ServiceRecord{def u0 com.follow.clash.other/.OtherService}\n'
        )
        self.assertEqual(service_components(text, 'com.follow.clash'),
                         ['.service.RemoteService'])

    def test_known_empty_service_query_is_zero(self):
        self.assertEqual(service_components('', 'com.follow.clash'), [])

    def test_unknown_service_output_or_duplicate_cannot_be_read_as_zero(self):
        for text in ['permission denied', '* ServiceRecord{broken}',
                     TEST_SERVICE + TEST_SERVICE,
                     TEST_SERVICE.replace(' u0 ', ' u10 ')]:
            with self.subTest(text=text), self.assertRaises(ValueError):
                service_components(text, 'com.follow.clash')

    def test_service_query_identity_is_validated(self):
        for package in ['', 'com.follow.clash/', 'com.follow.clash\n']:
            with self.subTest(package=package), self.assertRaises(ValueError):
                service_components(TEST_SERVICE, package)

    def test_current_network_projection_retains_facts_without_addresses(self):
        self.assertEqual(network_snapshot(NETWORKS), [
            {'network_id': 101, 'transport': 'MOBILE', 'state': 'CONNECTED',
             'owner_uid': None},
            {'network_id': 103, 'transport': 'WIFI', 'state': 'CONNECTED',
             'owner_uid': None},
        ])
        self.assertNotIn('private-address-canary', str(network_snapshot(NETWORKS)))

    def test_vpn_is_a_network_fact_with_optional_actual_owner(self):
        text = NETWORKS + (
            'NetworkAgentInfo{network{104} handle{450082295821} '
            'ni{VPN CONNECTED extra: } OwnerUid: 12345 Capabilities: NOT_VPN}\n'
        )
        self.assertEqual(network_snapshot(text)[-1], {
            'network_id': 104, 'transport': 'VPN', 'state': 'CONNECTED',
            'owner_uid': 12345,
        })

    def test_not_vpn_capability_does_not_create_a_vpn(self):
        rows = network_snapshot(NETWORKS.replace('Score(60)', 'Capabilities: NOT_VPN'))
        self.assertFalse(any(row['transport'] == 'VPN' for row in rows))

    def test_missing_malformed_extra_or_duplicate_network_is_unknown(self):
        cases = ['', 'permission denied', NETWORKS.replace('ni{WIFI', 'bad{WIFI'),
                 NETWORKS + 'NetworkAgentInfo{broken VPN}\n',
                 NETWORKS + NETWORKS.splitlines()[0],
                 NETWORKS.replace('CONNECTED extra: ims', 'UNKNOWN extra: ims')]
        for text in cases:
            with self.subTest(text=text), self.assertRaises(ValueError):
                network_snapshot(text)


class TestDiagnosticPackageVersion(unittest.TestCase):
    def test_prerelease_version_from_fixed_APK_manifest(self):
        text = ('Packages:\n Package [com.verstro.app.dev] (abc123):\n'
                ' userId=10398\n versionCode=24801 minSdk=24 targetSdk=36\n'
                ' versionName=1.4.21-rel002-io\n')
        self.assertEqual(package_dump_snapshot(text, '', 0),
                         {'uid': 10398, 'version_code': 24801,
                          'version_name': '1.4.21-rel002-io'})
        for value in ['1.4.21-secret value', '1.4.21-rel002-io\n versionName=1.4.21', '1.4.21-' + 'a' * 80]:
            with self.assertRaises(ValueError):
                package_dump_snapshot(text.replace('1.4.21-rel002-io', value), '', 0)

if __name__ == '__main__':
    unittest.main()
