import 'package:flutter_test/flutter_test.dart';
import 'quickjs_android_smoke.dart' show disposeRuntimeForQA;

void main() {
  test('先释放 Rust 桥，再核对初始化状态', () {
    final calls = <String>[];
    disposeRuntimeForQA(
      dispose: () => calls.add('dispose'),
      isInitialized: () {
        calls.add('check');
        return false;
      },
    );
    expect(calls, ['dispose', 'check']);
  });
  test('释放 Rust 桥失败时保留原异常', () {
    final error = StateError('bridge disposal failed');
    expect(
      () => disposeRuntimeForQA(
        dispose: () => throw error,
        isInitialized: () => false,
      ),
      throwsA(same(error)),
    );
  });
  test('释放后 Rust 桥仍处于初始化状态时判定失败', () {
    expect(
      () => disposeRuntimeForQA(dispose: () {}, isInitialized: () => true),
      throwsStateError,
    );
  });
}
