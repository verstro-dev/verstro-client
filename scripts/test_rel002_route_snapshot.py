import unittest
from rel002_route_snapshot import forwarding_path


def row(destination='128.0.0.0', mask='128.0.0.0', gateway='198.18.0.1', interface='utun8', flags='UP,GATEWAY,DONE,STATIC,PRCLONING'):
    return f'  destination: {destination}\n' + (f'  mask: {mask}\n' if mask else '') + f'  gateway: {gateway}\n  interface: {interface}\n  flags: <{flags}>\n'


class RouteProjectionTests(unittest.TestCase):
    def test_c1_observed_prefix_to_host_keeps_forwarding_path(self):
        for target in ['205.185.113.173', '168.144.45.134']:
            with self.subTest(target=target):
                self.assertEqual(forwarding_path(row(), target), forwarding_path(row(target, None, flags='UP,GATEWAY,HOST,DONE'), target))

    def test_real_gateway_and_interface_changes_still_differ(self):
        base = forwarding_path(row(), '205.185.113.173')
        for changed in [row(gateway='192.0.2.1'), row(interface='en0')]:
            self.assertNotEqual(base, forwarding_path(changed, '205.185.113.173'))

    def test_default_path_changes_still_differ(self):
        base = forwarding_path(row('default', 'default', '192.0.2.1', 'en0'), 'default')
        self.assertNotEqual(base, forwarding_path(row('default', 'default', '192.0.2.2', 'en0'), 'default'))

    def test_unknown_or_unusable_route_fails_closed(self):
        malformed = [row().replace('  gateway: 198.18.0.1\n', ''), row() + '  interface: en0\n', row('10.0.0.0', '255.0.0.0'), row(mask='255.0.255.0'), row(flags='UP,GATEWAY,REJECT'), row(flags='UP,GATEWAY,BLACKHOLE'), row(flags='GATEWAY'), row('205.185.113.173', None), row('168.144.45.134', None, flags='UP,GATEWAY,HOST'), row(gateway='unknown'), row().replace('  flags:', '  other:')]
        for text in malformed:
            with self.subTest(text=text):
                with self.assertRaises(ValueError):
                    forwarding_path(text, '205.185.113.173')

    def test_explicit_host_mask_requires_consistent_host_flag(self):
        target = '205.185.113.173'
        self.assertEqual(forwarding_path(row(target, '255.255.255.255', flags='UP,GATEWAY,HOST'), target), forwarding_path(row(target, None, flags='UP,GATEWAY,HOST'), target))
        for text in [row(target, '255.255.255.255', flags='UP,GATEWAY'), row(flags='UP,GATEWAY,HOST')]:
            with self.subTest(text=text):
                with self.assertRaises(ValueError):
                    forwarding_path(text, target)

    def test_remote_lookup_via_default_is_valid_but_changes_forwarding_path(self):
        target = '205.185.113.173'
        default = row('default', 'default', '192.0.2.1', 'en0')
        self.assertEqual(forwarding_path(default, target), {'query': target, 'gateway': '192.0.2.1', 'interface': 'en0'})
        self.assertNotEqual(forwarding_path(row(), target), forwarding_path(default, target))
        with self.assertRaises(ValueError):
            forwarding_path(row('default', 'default', flags='UP,GATEWAY,HOST'), 'default')
        for invalid in [row('default', None), row('default', '255.255.255.255'), row('default', 'default', flags='UP,GATEWAY,HOST')]:
            with self.subTest(invalid=invalid):
                with self.assertRaises(ValueError):
                    forwarding_path(invalid, target)

    def test_query_identity_is_preserved(self):
        self.assertNotEqual(forwarding_path(row(), '205.185.113.173'), forwarding_path(row(), '168.144.45.134'))

if __name__ == '__main__':
    unittest.main()
