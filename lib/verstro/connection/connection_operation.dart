/// 每个异步阶段前后检查同一启动意图，阻止停止/换账户后的迟到续接。
/// 不取消已经发给原生层的操作，也不以补偿停止误伤新的启动意图。
Future<bool> runCurrentConnectionSteps(
  bool Function() isCurrent,
  List<Future<void> Function()> steps,
) async {
  for (final step in steps) {
    if (!isCurrent()) return false;
    await step();
    if (!isCurrent()) return false;
  }
  return true;
}

/// isInit等待也是独立边界；不能等整个初始化stage结束才检查换代。
Future<bool> initializeCurrentConnectionCore({
  required bool Function() isCurrent,
  required Future<bool> Function() readInitialized,
  required Future<void> Function() initialize,
  required Future<void> Function() useExisting,
}) async {
  if (!isCurrent()) return false;
  final initialized = await readInitialized();
  if (!isCurrent()) return false;
  await (initialized ? useExisting : initialize)();
  return isCurrent();
}

/// preload迟到成功或错误均不能覆盖新代核心状态，也不展示旧错误原文。
Future<bool> connectCurrentConnectionCore({
  required bool Function() isCurrent,
  required Future<String> Function() preload,
  required void Function(String) publish,
}) async {
  if (!isCurrent()) return false;
  final message = await preload();
  if (!isCurrent()) return false;
  publish(message);
  return isCurrent();
}
