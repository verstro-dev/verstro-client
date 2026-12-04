import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/verstro/api/api_models.dart';
import 'package:fl_clash/verstro/managed_profiles.dart';
import 'package:fl_clash/verstro/profile_session.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/orders_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_auth.dart';

const managedUrl = 'https://test.invalid/a';

SubscriptionDto subscription(String? url) => SubscriptionDto.fromJson({
  'has_subscription': url != null,
  'subscription_url': url,
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'verstro_managed_profile_id': 1,
      ManagedProfileBinding.key(1): ManagedProfileBinding(
        1,
        1,
        managedUrl,
      ).encode(),
    });
  });

  test('only the owning account can use a managed profile', () async {
    final container = ProviderContainer.test(
      overrides: [
        authNotifierProvider.overrideWith(TestAuth.new),
        subscriptionProvider.overrideWith((ref) async {
          final owner = ref.watch(authNotifierProvider).asData?.value.user;
          return subscription(owner?.id == 1 ? managedUrl : null);
        }),
      ],
    );
    await container.read(authNotifierProvider.future);
    await container.read(subscriptionProvider.future);
    final profiles = container.read(verstroManagedProfilesProvider);
    final managed = Profile(
      id: 1,
      url: managedUrl,
      autoUpdateDuration: Duration.zero,
    );
    final manual = managed.copyWith(id: 2, url: 'https://test.invalid/local');
    expect(await profiles.allows(managed), isTrue);

    (container.read(authNotifierProvider.notifier) as TestAuth).switchUser(2);
    expect(await profiles.allows(managed), isFalse);
    expect(await profiles.allows(manual), isTrue);
  });

  test(
    'a previously managed profile without a binding stays blocked',
    () async {
      SharedPreferences.setMockInitialValues({'verstro_managed_profile_id': 1});
      final container = ProviderContainer.test(
        overrides: [
          authNotifierProvider.overrideWith(TestAuth.new),
          subscriptionProvider.overrideWith(
            (ref) async => subscription(managedUrl),
          ),
        ],
      );
      final profiles = container.read(verstroManagedProfilesProvider);
      expect(
        await profiles.allows(
          Profile(id: 1, url: managedUrl, autoUpdateDuration: Duration.zero),
        ),
        isFalse,
      );
    },
  );

  test(
    'a retired managed profile ID cannot be used by a stale editor',
    () async {
      SharedPreferences.setMockInitialValues({
        ManagedProfileBinding.key(1): 'retired',
      });
      final container = ProviderContainer.test(
        overrides: [
          authNotifierProvider.overrideWith(TestAuth.new),
          subscriptionProvider.overrideWith(
            (ref) async => subscription(managedUrl),
          ),
        ],
      );
      await container.read(authNotifierProvider.future);
      await container.read(subscriptionProvider.future);
      final profiles = container.read(verstroManagedProfilesProvider);
      expect(await profiles.isBound(1), isTrue);
      expect(
        await profiles.allows(
          Profile(id: 1, url: managedUrl, autoUpdateDuration: Duration.zero),
        ),
        isFalse,
      );
    },
  );
}
