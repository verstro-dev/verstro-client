import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_clash/verstro/connection/connection_monitor.dart';
import 'package:fl_clash/verstro/connection/connection_operation.dart';

void main() {
  for (final accountChange in [false, true]) {
    for (var paused = 0; paused < 4; paused++) {
      test('异步阶段$paused后${accountChange ? '换账户' : '停止'}不得继续旧启动', () async {
        final m = ConnectionMonitor(clock: () => 100, read: () async => null);
        addTearDown(m.dispose);
        final token = m.start();
        final pending = Completer<void>();
        final calls = <int>[];
        final result = runCurrentConnectionSteps(() => m.isCurrent(token), [
          for (var step = 0; step < 4; step++)
            () async {
              calls.add(step);
              if (step == paused) await pending.future;
            },
        ]);
        while (calls.length < paused + 1) {
          await Future<void>.value();
        }
        if (accountChange) {
          m.accountChanged();
        } else {
          m.stop();
        }
        m.start(); // 新意图也不能救活旧操作。
        pending.complete();
        expect(await result, false);
        expect(calls.length, paused + 1);
      });
    }
  }
  for (final initialized in [false, true]) {
    test('isInit=$initialized查询等待时撤销不能继续init或刷新', () async {
      final pending = Completer<bool>();
      var current = true, calls = 0;
      final result = initializeCurrentConnectionCore(
        isCurrent: () => current,
        readInitialized: () => pending.future,
        initialize: () async {
          calls++;
        },
        useExisting: () async {
          calls++;
        },
      );
      current = false;
      pending.complete(initialized);
      expect(await result, false);
      expect(calls, 0);
    });
  }
  for (final message in ['', 'preload_error']) {
    test('preload返回$message前撤销不能发布核心状态或通知', () async {
      final pending = Completer<String>();
      var current = true, published = 0;
      final result = connectCurrentConnectionCore(
        isCurrent: () => current,
        preload: () => pending.future,
        publish: (_) {
          published++;
        },
      );
      current = false;
      pending.complete(message);
      expect(await result, false);
      expect(published, 0);
    });
  }
  test('当前核心初始化和已有核心路径分别完整执行', () async {
    for (final initialized in [false, true]) {
      final calls = <String>[];
      expect(
        await connectCurrentConnectionCore(
          isCurrent: () => true,
          preload: () async => '',
          publish: (message) {
            expect(message, '');
            calls.add('connected');
          },
        ),
        true,
      );
      expect(
        await initializeCurrentConnectionCore(
          isCurrent: () => true,
          readInitialized: () async => initialized,
          initialize: () async {
            calls.add('init');
          },
          useExisting: () async {
            calls.add('groups');
          },
        ),
        true,
      );
      expect(calls, ['connected', initialized ? 'groups' : 'init']);
    }
  });
  test('当前操作顺序执行完整链且每步只一次', () async {
    final calls = <int>[];
    expect(
      await runCurrentConnectionSteps(() => true, [
        for (var i = 0; i < 4; i++)
          () async {
            calls.add(i);
          },
      ]),
      true,
    );
    expect(calls, [0, 1, 2, 3]);
  });
}
