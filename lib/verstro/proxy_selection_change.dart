/// Complete only for the owner that initiated this native selection request.
Future<void> finishProxySelectionChange({
  required bool Function() isCurrent,
  required Future<void> Function() change,
  required void Function() notifyFailure,
  required void Function() refreshGroups,
}) async {
  if (!isCurrent()) return;
  try {
    await change();
  } catch (_) {
    if (isCurrent()) notifyFailure();
  } finally {
    if (isCurrent()) refreshGroups();
  }
}
