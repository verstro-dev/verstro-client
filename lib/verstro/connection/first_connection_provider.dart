import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/backend_api.dart';
import '../providers/backend_api_provider.dart';
import 'connection_monitor_provider.dart';
import 'first_connection_client.dart';

class BackendFirstConnectionPoster implements FirstConnectionPoster {
  BackendFirstConnectionPoster(this._api);
  final BackendApi _api;

  @override
  Future<FirstConnectionReply> postJson(
    String path,
    Map<String, Object?> json,
  ) {
    return _send(path, json);
  }

  @override
  Future<FirstConnectionReply> postBytes(String path, List<int> body) {
    // Dio 只对 Uint8List 原样发送。普通 List 会被当成 JSON 数组。
    return _send(path, Uint8List.fromList(body));
  }

  Future<FirstConnectionReply> _send(String path, Object data) async {
    final response = await _api.postFirstConnection(path, data);
    return FirstConnectionReply(response.status, response.body);
  }
}

/// 本机隧道未确认时不领取挑战。确认后最多随隧道状态变化尝试，不挂在五秒轮询上。
final firstConnectionAttemptProvider = FutureProvider<FirstConnectionView>((
  ref,
) async {
  final tunnelConfirmed = ref.watch(
    connectionMonitorProvider.select((view) => view.snapshot.tunnelConfirmed),
  );
  if (!tunnelConfirmed) return const FirstConnectionView.unverified();
  try {
    final storage = await ref.watch(tokenStorageProvider.future);
    final token = await storage.getToken();
    if (!jwtHasSessionId(token ?? '')) {
      return const FirstConnectionView.unverified();
    }
    final api = await ref.watch(backendApiProvider.future);
    return await FirstConnectionClient(
      BackendFirstConnectionPoster(api),
    ).attempt(accessToken: token, ipFamily: 4);
  } catch (_) {
    return const FirstConnectionView.unverified();
  }
});
