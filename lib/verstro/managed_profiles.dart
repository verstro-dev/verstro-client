import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api/api_models.dart';
import 'profile_session.dart';
import 'providers/auth_provider.dart';
import 'providers/backend_api_provider.dart';
import 'providers/orders_provider.dart';

bool isVerstroManagedProfile(SharedPreferences preferences, int id) =>
    preferences.containsKey(ManagedProfileBinding.key(id)) ||
    preferences.getInt(_preferredKey) == id;

const _preferredKey = 'verstro_managed_profile_id';
const _retiredBinding = 'retired';

final verstroManagedProfilesProvider = Provider<VerstroManagedProfiles>((ref) {
  final managed = VerstroManagedProfiles(ref);
  ref.onDispose(managed._session.invalidate);
  if (!safeModeBuild) {
    ref.listen(initProvider, (_, ready) {
      if (ready) unawaited(managed.reconcile());
    });
    ref.listen(authNotifierProvider, (previous, next) {
      if (previous?.asData?.value.user?.id != next.asData?.value.user?.id) {
        managed._cachedSubscription = null;
        managed._loggingOutAccount = null;
        managed._session.invalidate();
        unawaited(managed.reconcile());
      }
    });
    ref.listen(subscriptionProvider, (previous, next) {
      final account = managed._accountId;
      final resolved = next.asData?.value;
      if (account == managed._loggingOutAccount) return;
      if (!next.isLoading && resolved != null && account != null) {
        managed._cachedSubscription = (
          account: account,
          subscription: resolved,
        );
      }
      if (previous?.asData?.value != resolved) {
        managed._session.invalidate();
        unawaited(managed.reconcile());
      }
    }, fireImmediately: true);
  }
  return managed;
});

class VerstroManagedProfiles {
  VerstroManagedProfiles(this._ref);

  final Ref _ref;
  final _session = ProfileSession();
  ({int account, SubscriptionDto subscription})? _cachedSubscription;
  int? _loggingOutAccount;

  int? get _accountId => _ref.read(authNotifierProvider).asData?.value.user?.id;

  String? get _activeUrl {
    final cached = _cachedSubscription;
    final account = _accountId;
    if (cached == null ||
        cached.account != account ||
        account == _loggingOutAccount) {
      return null;
    }
    final subscription = cached.subscription;
    final expiresAt = subscription.periodExpiresAt;
    if (!subscription.hasSubscription ||
        subscription.isExpired ||
        (expiresAt != null && !expiresAt.isAfter(DateTime.now())) ||
        subscription.subscriptionUrl?.isNotEmpty != true) {
      return null;
    }
    return subscription.subscriptionUrl;
  }

  Future<bool> allows(Profile? profile) async {
    if (profile == null) return true;
    final preferences = await _ref.read(sharedPreferencesProvider.future);
    final encoded = preferences.getString(
      ManagedProfileBinding.key(profile.id),
    );
    if (encoded == null) return preferences.getInt(_preferredKey) != profile.id;
    final binding = ManagedProfileBinding.decode(encoded);
    final url = _activeUrl;
    return binding?.matches(_accountId, profile.id, url) == true &&
        profile.url == url;
  }

  Future<bool> isBound(int profileId) async {
    final preferences = await _ref.read(sharedPreferencesProvider.future);
    return isVerstroManagedProfile(preferences, profileId);
  }

  Future<bool> refreshBound(Profile profile) async {
    if (!await isBound(profile.id)) {
      return false;
    }
    final account = _accountId;
    final url = _activeUrl;
    if (account != null && url != null && await allows(profile)) {
      await _sync(account, url, force: true);
    }
    return true;
  }

  Future<void> reconcile() async {
    if (!_ref.mounted || !_ref.read(initProvider)) return;
    try {
      final profile = _ref.read(currentProfileProvider);
      if (!await allows(profile) &&
          _ref.mounted &&
          _ref.read(currentProfileIdProvider) == profile?.id) {
        if (_ref.read(isStartProvider)) {
          await _ref.read(setupActionProvider.notifier).setRunning(false);
        }
      }
      if (!_ref.mounted) return;
      final account = _accountId;
      final url = _activeUrl;
      if (account == null ||
          url == null ||
          _ref.read(subscriptionProvider).asData == null)
        return;
      await _sync(account, url);
    } on StaleProfileUpdate {
      return;
    } catch (error) {
      commonPrint.log(
        'Managed subscription refresh failed: ${error.runtimeType}',
      );
    }
  }

  Future<void> _sync(int account, String url, {bool force = false}) async {
    final current = _session.capture(
      () => _ref.mounted && _accountId == account && _activeUrl == url,
    );
    final cancel = CancelToken();
    await _session.run(current, (current) async {
      final preferences = await _ref.read(sharedPreferencesProvider.future);
      checkProfileSession(current);
      final profiles = _ref.read(profilesProvider);
      final preferredId = preferences.getInt(_preferredKey);
      final previous = profiles.getProfile(preferredId ?? -1);
      final binding = previous == null
          ? null
          : ManagedProfileBinding.decode(
              preferences.getString(ManagedProfileBinding.key(previous.id)),
            );
      final reuse =
          previous != null &&
          binding?.matches(account, previous.id, previous.url) == true;
      final target = reuse
          ? previous.forSubscriptionUrl(url, keepSettings: true)
          : Profile.normal(label: appDisplayName, url: url);
      if (!force &&
          reuse &&
          previous.url == url &&
          previous.lastUpdateDate != null &&
          !(previous.lastUpdateDate!
              .add(previous.autoUpdateDuration)
              .isBeforeNow) &&
          await (await previous.file).length() > 0) {
        return;
      }
      final core = _ref.read(coreHandlerProvider);
      bool stillOwnsTarget() =>
          current() &&
          (!reuse ||
              _ref.read(profilesProvider).getProfile(target.id)?.url ==
                  previous.url);
      var updated = await target.update(
        validate: core.validateProfile,
        isCurrent: stillOwnsTarget,
        cancelToken: cancel,
      );
      checkProfileSession(stillOwnsTarget);
      if (reuse) {
        final latest = _ref.read(profilesProvider).getProfile(target.id)!;
        updated = latest
            .forSubscriptionUrl(url, keepSettings: true)
            .copyWith(
              lastUpdateDate: updated.lastUpdateDate,
              subscriptionInfo: updated.subscriptionInfo,
            );
      }
      final key = ManagedProfileBinding.key(updated.id);
      if (!await preferences.setString(
        key,
        ManagedProfileBinding(account, updated.id, url).encode(),
      )) {
        throw StateError('Managed profile binding could not be stored');
      }
      checkProfileSession(current);
      if (!await preferences.setInt(_preferredKey, updated.id)) {
        throw StateError('Managed profile identity could not be stored');
      }
      checkProfileSession(current);
      final selected = _ref.read(currentProfileIdProvider);
      _ref.read(profilesActionProvider.notifier).putProfile(updated);
      if (selected == null || selected == preferredId) {
        _ref.read(currentProfileIdProvider.notifier).value = updated.id;
        _ref
            .read(setupActionProvider.notifier)
            .applyProfileDebounce(force: true, silence: true);
      }
      if (previous != null && previous.id != updated.id && binding != null) {
        checkProfileSession(current);
        await _retire(preferences, previous.id);
      }
    }, cancel: () => cancel.cancel());
  }

  Future<void> logout() async {
    final account = _accountId;
    _session.invalidate();
    if (account == null) return;
    _loggingOutAccount = account;
    final current = _session.capture(
      () => _ref.mounted && _accountId == account,
    );
    await _session.run(current, (current) async {
      final preferences = await _ref.read(sharedPreferencesProvider.future);
      checkProfileSession(current);
      final managed = [
        for (final profile in _ref.read(profilesProvider))
          if (ManagedProfileBinding.decode(
                preferences.getString(ManagedProfileBinding.key(profile.id)),
              )?.accountId ==
              account)
            profile.id,
      ];
      final setup = _ref.read(setupActionProvider.notifier);
      if (managed.contains(_ref.read(currentProfileIdProvider))) {
        await setup.setRunning(false);
      }
      for (final id in managed) {
        checkProfileSession(current);
        await _retire(preferences, id);
      }
      if (managed.contains(preferences.getInt(_preferredKey))) {
        await preferences.remove(_preferredKey);
      }
    });
  }

  Future<void> _retire(SharedPreferences preferences, int id) async {
    // Keep the ID reserved if an editor or backup still holds an old profile.
    if (!await preferences.setString(
      ManagedProfileBinding.key(id),
      _retiredBinding,
    )) {
      throw StateError('Managed profile binding could not be retired');
    }
    await _ref.read(profilesActionProvider.notifier).deleteProfile(id);
  }
}
