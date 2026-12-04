import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';

class ManagedProfileBinding {
  ManagedProfileBinding(this.accountId, this.profileId, String url)
    : source = sha256.convert(utf8.encode(url)).toString();
  ManagedProfileBinding._(this.accountId, this.profileId, this.source);
  final int accountId, profileId;
  final String source;
  static String key(int profileId) => 'verstro_profile_binding_$profileId';
  String encode() => jsonEncode({
    'account': accountId,
    'profile': profileId,
    'source': source,
  });
  static ManagedProfileBinding? decode(String? value) {
    try {
      final v = jsonDecode(value ?? 'null');
      if (v is! Map ||
          v['account'] is! int ||
          v['profile'] is! int ||
          v['account'] <= 0 ||
          v['profile'] <= 0 ||
          v['source'] is! String ||
          !RegExp(r'^[0-9a-f]{64}$').hasMatch(v['source'])) {
        return null;
      }
      return ManagedProfileBinding._(v['account'], v['profile'], v['source']);
    } catch (_) {
      return null;
    }
  }

  bool matches(int? account, int? profile, String? url) =>
      url != null &&
      account == accountId &&
      profile == profileId &&
      source == sha256.convert(utf8.encode(url)).toString();
}

class StaleProfileUpdate implements Exception {
  const StaleProfileUpdate();
}

void checkProfileSession(bool Function()? current) {
  if (current?.call() == false) throw const StaleProfileUpdate();
}

/// The staged file is owned by this operation and lives beside the destination.
/// Only a fully copied, still-current file can replace the previous cache.
Future<void> commitProfileFile(
  File source,
  File destination,
  File staged, {
  bool Function()? isCurrent,
}) async {
  checkProfileSession(isCurrent);
  if (await staged.exists()) throw StateError('Profile staging path occupied');
  checkProfileSession(isCurrent);
  try {
    await destination.parent.create(recursive: true);
    checkProfileSession(isCurrent);
    await source.copy(staged.path);
    checkProfileSession(isCurrent);
    // No event-loop yield between the last ownership check and publication.
    staged.renameSync(destination.path);
  } finally {
    if (await staged.exists()) await staged.delete();
  }
}

/// One writer for managed profile files across Application/account lifetimes.
/// A new account waits for any submitted old file write to finish, while the
/// old result can never publish into the new provider scope or core.
class ProfileSession {
  Object _generation = Object();
  Future<void> _tail = Future.value();
  final _cancel = <void Function()>{};

  void invalidate() {
    _generation = Object();
    for (final cancel in _cancel.toList()) {
      cancel();
    }
  }

  bool Function() capture(bool Function() current) {
    final generation = _generation;
    return () => identical(generation, _generation) && current();
  }

  Future<T?> prepareAndRun<T>(
    bool Function() current, {
    required Future<bool> Function() prepare,
    required Future<T> Function(bool Function() current) action,
  }) async {
    checkProfileSession(current);
    if (!await prepare()) return null;
    checkProfileSession(current);
    return run(current, action);
  }

  Future<T> run<T>(
    bool Function() current,
    Future<T> Function(bool Function() current) action, {
    void Function()? cancel,
  }) async {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    await previous;
    try {
      checkProfileSession(current);
      if (cancel != null) _cancel.add(cancel);
      final result = await action(current);
      checkProfileSession(current);
      return result;
    } finally {
      if (cancel != null) _cancel.remove(cancel);
      done.complete();
    }
  }
}

bool managedProfileReady({
  required bool signedIn,
  required bool subscriptionReady,
  required String? subscriptionUrl,
  required String? profileUrl,
  required bool downloaded,
}) =>
    signedIn &&
    subscriptionReady &&
    subscriptionUrl != null &&
    subscriptionUrl.isNotEmpty &&
    profileUrl == subscriptionUrl &&
    downloaded;
