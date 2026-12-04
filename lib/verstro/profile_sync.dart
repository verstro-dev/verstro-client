// Managed source update plan. keepId is the existing canonical/template.
// The controller commits changed or unverified sources to a fresh slot before
// cleanup, and removes only duplicates already bound to the same account.
// Unknown and other-account profiles remain untouched.

enum VerstroProfileAction { import, replace, skip, refresh }

class VerstroProfilePlan {
  final VerstroProfileAction action;
  // Existing canonical to use as a template. A changed source is committed
  // to a new file/id before the previous canonical is removed.
  final int? keepId;
  final List<int> deleteIds; // 多余 profile, 删除(清理重复)

  const VerstroProfilePlan(
    this.action, {
    this.keepId,
    this.deleteIds = const [],
  });
}

/// 决定如何把目标订阅 [targetUrl] 同步到本地 profile。
/// [managedId] 上次记录的托管 profile id (可空); [profiles] 现有 profile 的 (id,url)。
VerstroProfilePlan planVerstroProfile(
  int? managedId,
  List<({int id, String url})> profiles,
  String targetUrl, {
  bool forceRefresh = false,
}) {
  if (profiles.isEmpty) {
    return const VerstroProfilePlan(VerstroProfileAction.import);
  }
  // canonical: 优先 managedId 命中的, 否则第一个
  var canonical = profiles.first;
  if (managedId != null) {
    final idx = profiles.indexWhere((p) => p.id == managedId);
    if (idx != -1) canonical = profiles[idx];
  }
  final deleteIds = [
    for (final p in profiles)
      if (p.id != canonical.id) p.id,
  ];
  final action = canonical.url == targetUrl
      ? (forceRefresh
            ? VerstroProfileAction.refresh
            : VerstroProfileAction.skip)
      : VerstroProfileAction.replace;
  return VerstroProfilePlan(action, keepId: canonical.id, deleteIds: deleteIds);
}
