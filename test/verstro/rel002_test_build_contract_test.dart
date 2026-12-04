import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/proxy.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/common/system_dns.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/verstro/verstro_flags.dart';
import 'package:flutter_test/flutter_test.dart';

class _DnsFixture implements SystemDnsStore, SystemDnsPort {
  int writes = 0;

  @override
  Future<SystemDnsRecord?> read() async =>
      const SystemDnsRecord(service: 'Fixture', servers: ['127.0.0.1']);

  @override
  Future<void> clear() async {}

  @override
  Future<bool> writeDnsServers(String service, List<String> servers) async {
    writes++;
    return true;
  }
}

void main() {
  test('REL-002 disabled TUN keeps auto-route off', () {
    const disabled = Tun(enable: false);
    expect(disabled.coreJson['enable'], false);
    expect(disabled.coreJson['auto-route'], !kRel002TestBuild);
    expect(const Tun(enable: true).coreJson['auto-route'], true);
  });

  test('REL-002 uses a separate display name and socket', () {
    if (kRel002TestBuild) {
      expect(appDisplayName, 'Verstro REL-002 Test');
      expect(unixSocketPath, startsWith('/tmp/VerstroRel002TestSocket_'));
      expect(systemProxyQueue, isNull);
    } else {
      expect(appDisplayName, 'Verstro');
      expect(unixSocketPath, startsWith('/tmp/FlClashSocket_'));
      if (system.isDesktop && !safeModeBuild) expect(systemProxyQueue, isNotNull);
    }
  });

  test('REL-002 DNS recovery does not write system DNS', () async {
    final fixture = _DnsFixture();
    await restoreLegacySystemDns(port: fixture, store: fixture);
    expect(fixture.writes, kRel002TestBuild ? 0 : 1);
  });
}
