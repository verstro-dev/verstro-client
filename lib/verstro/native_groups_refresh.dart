import 'package:fl_clash/models/models.dart';
import 'profile_session.dart';

/// Invalidate at scheduling time: a delayed older read cannot restore a witness.
class NativeGroupsRefresh {
  int _ticket = 0;

  Future<void> Function() schedule({
    required bool Function() isCurrent,
    required Future<List<Group>> Function() read,
    required void Function() invalidate,
    required void Function(List<Group>) publish,
    required void Function(Object) onError,
  }) {
    final ticket = ++_ticket;
    invalidate();
    bool current() => ticket == _ticket && isCurrent();
    return () async {
      if (!current()) return;
      try {
        final groups = await read();
        if (current()) publish(groups);
      } catch (error) {
        if (current()) onError(error);
      }
    };
  }
}

/// Read-only groups also support the unchanged anonymous/manual-profile owner.
bool Function() captureNativeGroupsRead({
  required ProfileSession session,
  required bool Function() ownerCurrent,
  required int? Function() accountId,
  required int? Function() profileId,
}) {
  if (!ownerCurrent()) return () => false;
  final account = accountId();
  final profile = profileId();
  return session.capture(
    () => ownerCurrent() && accountId() == account && profileId() == profile,
  );
}
