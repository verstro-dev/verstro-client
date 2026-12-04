import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_truth.dart';
import 'package:fl_clash/verstro/connection/probe_protocol.dart';

const nonce = '0123456789abcdef0123456789abcdef';
Map<String, Object> payload({String ip = '8.8.8.8', int family = 4}) => {
  'schema': 'verstro.connectivity-observation/v1',
  'nonce': nonce,
  'observed_ip': ip,
  'ip_family': family,
  'source': 'cloudflare_edge_peer',
};
Map<String, List<String>> headers() => {
  'content-type': ['application/json; charset=utf-8'],
  'cache-control': ['private, no-store, max-age=0'],
  'cdn-cache-control': ['no-store'],
};
ProbeResponse response({
  String? text,
  List<int>? bytes,
  int status = 200,
  Map<String, List<String>>? fields,
}) => ProbeResponse(
  status: status,
  headers: fields ?? headers(),
  body: ProbeBody.fromBytes(
    bytes ?? utf8.encode(text ?? jsonEncode(payload())),
  ),
  dnsVerified: true,
  tlsVerified: true,
);
final baseline = ProbeEgressBaseline({
  IpFamily.ipv4: {'8.8.8.8'},
  IpFamily.ipv6: {'2606:4700:4700::1111'},
}, version: 2);
Future<ProbeOutcome> decode(
  ProbeResponse r, {
  IpFamily family = IpFamily.ipv4,
}) => decodeProbeResponse(r, nonce: nonce, family: family, baseline: baseline);

void main() {
  test('请求固定HTTPS GET，无代理重定向及身份字段', () {
    final r = ProbeRequest(
      origin: 'https://probe.example.invalid',
      nonce: nonce,
      family: IpFamily.ipv4,
      deadlineMs: 10000,
      dnsDeadlineMs: 3000,
    );
    expect(r.uri.toString(), 'https://probe.example.invalid/v1/observe');
    expect(r.method, 'GET');
    expect(r.followRedirects, isFalse);
    expect(r.useExplicitProxy, isFalse);
    expect(r.headers, {
      'X-Verstro-Probe-Nonce': nonce,
      'Accept': 'application/json',
    });
    expect(() => r.headers['Cookie'] = 'x', throwsUnsupportedError);
    expect(ProbeRequest.newNonce(), matches(RegExp(r'^[0-9a-f]{32}$')));
    expect(ProbeRequest.newNonce(), isNot(ProbeRequest.newNonce()));
  });
  for (final origin in [
    'http://example.invalid',
    'https://u:p@example.invalid',
    'https://example.invalid/',
    'https://example.invalid?q=x',
    'https://example.invalid#x',
    'https://example.invalid:444',
    'https://',
  ]) {
    test('拒绝不规范origin $origin', () {
      expect(
        () => ProbeRequest(
          origin: origin,
          nonce: nonce,
          family: IpFamily.ipv4,
          deadlineMs: 10,
          dnsDeadlineMs: 3,
        ),
        throwsArgumentError,
      );
    });
  }
  test('nonce与deadline严格校验', () {
    for (final n in ['', '$nonce\n', nonce.toUpperCase()]) {
      expect(
        () => ProbeRequest(
          origin: 'https://p.invalid',
          nonce: n,
          family: IpFamily.ipv4,
          deadlineMs: 10,
          dnsDeadlineMs: 3,
        ),
        throwsArgumentError,
      );
    }
  });
  test('当前nonce与白名单匹配，结果不携带原始IP', () async {
    final r = await decode(response());
    expect(r.payload, ProbeCheck.passed);
    expect(r.nonce, ProbeCheck.passed);
    expect(r.egress, ProbeCheck.passed);
    expect(r.family, ProbeCheck.passed);
    expect(r.toString(), isNot(contains('8.8.8.8')));
  });
  for (final status in [201, 301, 400, 403, 429, 503]) {
    test('状态$status不成功', () async {
      expect(
        (await decode(response(status: status))).payload,
        ProbeCheck.failed,
      );
    });
  }
  for (final field in ['content-type', 'cache-control', 'cdn-cache-control']) {
    test('缺少$field拒绝', () async {
      final h = headers()..remove(field);
      expect((await decode(response(fields: h))).payload, ProbeCheck.failed);
    });
  }
  test('HTML、重复内容类型、Cookie、假no-store拒绝', () async {
    for (final h in [
      headers()..['content-type'] = ['text/html'],
      headers()..['Content-Type'] = ['application/json'],
      headers()..['set-cookie'] = ['id=1'],
      headers()..['cache-control'] = ['x-no-store'],
    ]) {
      expect((await decode(response(fields: h))).payload, ProbeCheck.failed);
    }
  });
  for (final bad in [
    '<html/>',
    '{}',
    '[]',
    jsonEncode({...payload(), 'extra': true}),
    jsonEncode({...payload(), 'schema': 'wrong'}),
    jsonEncode({...payload(), 'source': 'wrong'}),
    jsonEncode({...payload(), 'ip_family': '4'}),
    jsonEncode({...payload(), 'ip_family': 4.0}),
    '{"nonce":"x",${jsonEncode(payload()).substring(1)}',
    '{"no\\u006ece":"x",${jsonEncode(payload()).substring(1)}',
    '${jsonEncode(payload())} trailing',
    '${jsonEncode(payload()).substring(0, jsonEncode(payload()).length - 1)},}',
  ]) {
    test('坏载荷拒绝 ${bad.length} ${bad.hashCode}', () async {
      expect((await decode(response(text: bad))).payload, ProbeCheck.failed);
    });
  }
  test('严格UTF8与流式4096字节上限', () async {
    expect((await decode(response(bytes: [0xff]))).payload, ProbeCheck.failed);
    expect(
      (await decode(response(text: ' ' * 4097))).payload,
      ProbeCheck.failed,
    );
    final body = jsonEncode(payload());
    expect(
      (await decode(response(text: body.padRight(4096)))).payload,
      ProbeCheck.passed,
    );
    final feed = ProbeBody();
    feed.add(List.filled(4097, 32));
    expect(feed.isClosed, isTrue);
    feed.add(utf8.encode(jsonEncode(payload())));
    final r = ProbeResponse(status: 200, headers: headers(), body: feed);
    expect((await decode(r)).payload, ProbeCheck.failed);
    expect(feed.isCancelled, isTrue);
  });
  test('生产者失败只传固定状态，不接收异常原文', () async {
    final feed = ProbeBody()..fail();
    expect(
      (await decode(
        ProbeResponse(status: 200, headers: headers(), body: feed),
      )).payload,
      ProbeCheck.failed,
    );
  });
  test('不再接受外部Stream或其onCancel回调', () {
    dynamic raw = const Stream<List<int>>.empty();
    expect(
      () => ProbeResponse(status: 200, headers: headers(), body: raw),
      throwsA(isA<TypeError>()),
    );
  });
  test('分块缓冲有界且拷贝生产者数据，结束后不能追加', () async {
    final feed = ProbeBody();
    final encoded = utf8.encode(jsonEncode(payload()));
    final first = encoded.sublist(0, 20);
    feed.add(first);
    first.fillRange(0, first.length, 0);
    feed.add(encoded.sublist(20));
    feed.finish();
    feed.add([0]);
    expect(
      (await decode(
        ProbeResponse(status: 200, headers: headers(), body: feed),
      )).payload,
      ProbeCheck.passed,
    );
  });
  test('订阅前累计超限也失败关闭', () async {
    final feed = ProbeBody();
    feed.add(List.filled(2048, 32));
    feed.add(List.filled(2049, 32));
    expect(feed.isClosed, isTrue);
    expect(
      (await decode(
        ProbeResponse(status: 200, headers: headers(), body: feed),
      )).payload,
      ProbeCheck.failed,
    );
  });
  test('nonce不匹配不能通过', () async {
    expect(
      (await decode(
        response(text: jsonEncode({...payload(), 'nonce': 'a' * 32})),
      )).nonce,
      ProbeCheck.failed,
    );
  });
  test('不同出口和地址族分别失败', () async {
    expect(
      (await decode(response(text: jsonEncode(payload(ip: '1.1.1.1'))))).egress,
      ProbeCheck.failed,
    );
    expect(
      (await decode(
        response(
          text: jsonEncode(payload(ip: '2606:4700:4700::1111', family: 6)),
        ),
      )).family,
      ProbeCheck.failed,
    );
  });
  test('IPv6按字节规范化，拒绝端口/zone/空白/地址族矛盾', () async {
    final good = await decode(
      response(
        text: jsonEncode(payload(ip: '2606:4700:4700:0:0:0:0:1111', family: 6)),
      ),
      family: IpFamily.ipv6,
    );
    expect(good.egress, ProbeCheck.passed);
    for (final ip in [
      '8.8.8.8:443',
      ' 8.8.8.8',
      '8.8.8.8\n',
      'abc',
      'fe80::1%en0',
      '::ffff:8.8.8.8',
    ]) {
      expect(
        (await decode(response(text: jsonEncode(payload(ip: ip))))).payload,
        ProbeCheck.failed,
      );
    }
  });
  test('白名单不可变且无效/错族地址配置失败关闭', () {
    final source = {
      IpFamily.ipv4: {'8.8.8.8'},
    };
    final b = ProbeEgressBaseline(source, version: 2);
    source[IpFamily.ipv4]!.add('1.1.1.1');
    expect(b.matches(IpFamily.ipv4, '1.1.1.1'), isFalse);
    expect(
      () => ProbeEgressBaseline({
        IpFamily.ipv4: {'::1'},
      }, version: 2),
      throwsArgumentError,
    );
  });
}
