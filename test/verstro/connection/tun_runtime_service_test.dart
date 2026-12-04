import 'dart:convert';

import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/core/desktop/lifecycle.dart';
import 'package:fl_clash/core/desktop/rpc_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../core/desktop/fakes.dart';

class _TestLifecycle implements DesktopCoreLifecycleController {
  @override
  Stream<DesktopCoreFailure> get crashEvents => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, Object?> wire() => {
  'schema': 'verstro.tun-runtime/v1',
  'instance': 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
  'revision': '1',
  'supported': true,
  'engine_running': true,
  'tun_created': true,
  'interface_up': true,
};

void main() {
  test('TUN read remains single flight until the framed reply', () async {
    final transport = FakeDesktopCoreTransport.connected();
    final client = CoreRpcClient(transport);
    final service = CoreService.forTesting(
      lifecycle: _TestLifecycle(),
      rpcClient: client,
    );
    final initial = service.getTunRuntimeState();
    expect(await initial, isNull);
    expect(transport.sentMessages, hasLength(1));
    final first = jsonDecode(transport.sentMessages.single) as Map;
    expect(first['method'], 'core.tunRuntime');
    expect(await service.getTunRuntimeState(), isNull);
    expect(transport.sentMessages, hasLength(1));
    transport.addJson({'id': first['id'], 'result': wire()});
    await pumpEventQueue();

    final next = service.getTunRuntimeState();
    await pumpEventQueue();
    final second = jsonDecode(transport.sentMessages.last) as Map;
    expect(second['id'], isNot(first['id']));
    transport.addJson({'id': second['id'], 'result': wire()});
    await pumpEventQueue();
    expect((await next)?.confirmed, isTrue);
    await client.close();
    await transport.close();
  });

  test('disconnect ends the pending read for that connection', () async {
    final transport = FakeDesktopCoreTransport.connected();
    final client = CoreRpcClient(transport);
    final service = CoreService.forTesting(
      lifecycle: _TestLifecycle(),
      rpcClient: client,
    );
    final pending = service.getTunRuntimeState();
    await pumpEventQueue();
    transport.disconnect(1);
    await pumpEventQueue();
    expect(await pending, isNull);
    expect(await service.getTunRuntimeState(), isNull);
    expect(transport.sentMessages, hasLength(1));
    await client.close();
    await transport.close();
  });
}
