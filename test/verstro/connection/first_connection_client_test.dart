import 'dart:convert';

import 'package:fl_clash/verstro/connection/first_connection_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('没有会话编号时不请求，也不显示已首连', () async {
    final poster = _Poster();
    final view = await FirstConnectionClient(
      poster,
    ).attempt(accessToken: _jwt(), ipFamily: 4);
    expect(view.recorded, isFalse);
    expect(poster.calls, isEmpty);
  });

  test('503 或没有探针签名时保持未验证', () async {
    final unavailable = _Poster(status: 503);
    final unavailableView = await FirstConnectionClient(
      unavailable,
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(unavailableView.recorded, isFalse);
    expect(unavailable.calls, ['/v1/first-connection/challenges']);

    final issued = _Poster(status: 201, body: {'challenge': 'opaque'});
    final unsigned = await FirstConnectionClient(
      issued,
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(unsigned.recorded, isFalse);
    expect(issued.calls, ['/v1/first-connection/challenges']);
  });

  test('只有真实账户的接受结果才记录首连', () async {
    final real = _Poster(
      status: 200,
      body: {'outcome': 'established', 'account_class': 'real'},
      issue: _issued(),
    );
    final recorded = await FirstConnectionClient(
      real,
      signer: _Signer([1, 2, 3]),
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(recorded.recorded, isTrue);
    expect(real.calls, [
      '/v1/first-connection/challenges',
      '/v1/first-connection/receipts',
    ]);

    final synthetic = _Poster(
      status: 200,
      body: {'outcome': 'not_real', 'account_class': 'synthetic'},
      issue: _issued(),
    );
    final hidden = await FirstConnectionClient(
      synthetic,
      signer: _Signer([1]),
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(hidden.recorded, isFalse);
  });

  test('挑战过期、地址族不一致或不是32字节时不签名', () async {
    final expiredSigner = _Signer([1]);
    final expired = await FirstConnectionClient(
      _Poster(issue: _issued(expiresAt: 10)),
      signer: expiredSigner,
      nowSeconds: () => 11,
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(expired.recorded, isFalse);
    expect(expiredSigner.calls, 0);

    final wrongFamily = _Signer([1]);
    final mismatched = await FirstConnectionClient(
      _Poster(issue: _issued(ipFamily: 6)),
      signer: wrongFamily,
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(mismatched.recorded, isFalse);
    expect(wrongFamily.calls, 0);

    final malformed = _Signer([1]);
    final rejected = await FirstConnectionClient(
      _Poster(issue: _issued(challenge: 'opaque')),
      signer: malformed,
    ).attempt(accessToken: _jwt(jti: 'session'), ipFamily: 4);
    expect(rejected.recorded, isFalse);
    expect(malformed.calls, 0);
  });
}

const _challenge = 'CQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQk';

FirstConnectionReply _issued({
  String challenge = _challenge,
  int expiresAt = 4000000000,
  int ipFamily = 4,
}) {
  return FirstConnectionReply(201, {
    'challenge': challenge,
    'expires_at': expiresAt,
    'ip_family': ipFamily,
  });
}

String _jwt({String? jti}) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none'})}.${encode({'sub': '1', 'jti': jti})}.sig';
}

class _Signer implements FirstConnectionReceiptSigner {
  _Signer(this.receipt);
  final List<int>? receipt;
  var calls = 0;
  @override
  Future<List<int>?> sign(String challenge) async {
    calls += 1;
    return receipt;
  }
}

class _Poster implements FirstConnectionPoster {
  _Poster({this.status = 201, this.body = const {}, this.issue});
  final int status;
  final Map<String, dynamic> body;
  final FirstConnectionReply? issue;
  final calls = <String>[];

  @override
  Future<FirstConnectionReply> postJson(
    String path,
    Map<String, Object?> json,
  ) async {
    calls.add(path);
    return issue ?? FirstConnectionReply(status, body);
  }

  @override
  Future<FirstConnectionReply> postBytes(String path, List<int> body) async {
    calls.add(path);
    return FirstConnectionReply(status, this.body);
  }
}
