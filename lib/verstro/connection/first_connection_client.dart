import 'dart:convert';

/// 服务端首连只在接受结果明确为真实账户时成立。
class FirstConnectionView {
  const FirstConnectionView.unverified() : recorded = false;
  const FirstConnectionView.recorded() : recorded = true;

  final bool recorded;
}

class FirstConnectionReply {
  const FirstConnectionReply(this.status, this.body);
  final int status;
  final Map<String, dynamic> body;
}

abstract interface class FirstConnectionPoster {
  Future<FirstConnectionReply> postJson(String path, Map<String, Object?> json);
  Future<FirstConnectionReply> postBytes(String path, List<int> body);
}

/// 没有探针签名器时，客户端不得伪造回执。
abstract interface class FirstConnectionReceiptSigner {
  Future<List<int>?> sign(String challenge);
}

bool jwtHasSessionId(String token) {
  final parts = token.split('.');
  if (parts.length != 3 || parts.any((part) => part.isEmpty)) return false;
  try {
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final decoded = jsonDecode(payload);
    if (decoded is! Map<String, dynamic>) return false;
    final sessionId = decoded['jti'];
    return sessionId is String && sessionId.isNotEmpty;
  } catch (_) {
    return false;
  }
}

class FirstConnectionClient {
  const FirstConnectionClient(this._poster, {this.signer, this.nowSeconds});

  final FirstConnectionPoster _poster;
  final FirstConnectionReceiptSigner? signer;
  final int Function()? nowSeconds;

  Future<FirstConnectionView> attempt({
    required String? accessToken,
    required int ipFamily,
  }) async {
    if (accessToken == null || !jwtHasSessionId(accessToken)) {
      return const FirstConnectionView.unverified();
    }
    try {
      final issued = await _poster.postJson('/v1/first-connection/challenges', {
        'ip_family': ipFamily,
      });
      if (issued.status != 201 || signer == null) {
        return const FirstConnectionView.unverified();
      }
      final now =
          nowSeconds?.call() ?? DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final challenge = issued.body['challenge'];
      if (challenge is! String ||
          !firstConnectionChallengeUsable(
            challenge: challenge,
            expiresAt: issued.body['expires_at'],
            responseFamily: issued.body['ip_family'],
            requestedFamily: ipFamily,
            nowSeconds: now,
          )) {
        return const FirstConnectionView.unverified();
      }
      final receipt = await signer!.sign(challenge);
      if (receipt == null || receipt.isEmpty) {
        return const FirstConnectionView.unverified();
      }
      final accepted = await _poster.postBytes(
        '/v1/first-connection/receipts',
        receipt,
      );
      if (accepted.status != 200) return const FirstConnectionView.unverified();
      final outcome = accepted.body['outcome'];
      final accountClass = accepted.body['account_class'];
      if ((outcome == 'established' || outcome == 'existing') &&
          accountClass == 'real') {
        return const FirstConnectionView.recorded();
      }
      return const FirstConnectionView.unverified();
    } catch (_) {
      return const FirstConnectionView.unverified();
    }
  }
}

/// 挑战必须是 32 字节的无填充 base64url，且响应里的地址族和截止时间与本次请求一致。
bool firstConnectionChallengeUsable({
  required String challenge,
  required Object? expiresAt,
  required Object? responseFamily,
  required int requestedFamily,
  required int nowSeconds,
}) {
  if (expiresAt is! int || responseFamily is! int) return false;
  if (responseFamily != requestedFamily || expiresAt <= nowSeconds) {
    return false;
  }
  try {
    final raw = base64Url.decode(base64Url.normalize(challenge));
    return raw.length == 32 &&
        base64Url.encode(raw).replaceAll('=', '') == challenge;
  } catch (_) {
    return false;
  }
}
