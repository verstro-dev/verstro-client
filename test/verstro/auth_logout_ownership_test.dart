import 'dart:async';

import 'package:fl_clash/verstro/api/api_models.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/backend_api_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends AuthNotifier {
  final entered = Completer<void>(), released = Completer<void>();
  AuthState user(int id) => AuthState(
    user: UserDto(
      id: id,
      email: '$id@example.test',
      emailVerifiedAt: null,
      createdAt: DateTime.utc(2026),
    ),
  );
  @override
  Future<AuthState> build() async => user(1);
  @override
  Future<void> teardownForLogout() {
    entered.complete();
    return released.future;
  }

  void signedInAs(int id) => state = AsyncData(user(id));

  void refreshMetadata() =>
      state = AsyncData(state.value!.copyWith(error: 'updated metadata'));
}

class _Backend extends BackendApi {
  _Backend(TokenStorage token)
    : super(baseUrl: 'https://api.example.test/api/billing', token: token);
  final meEntered = Completer<void>();
  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async => AuthResult(
    accessToken: 'session-a',
    tokenType: 'Bearer',
    expiresIn: 86400,
    user: UserDto(
      id: 1,
      email: email,
      emailVerifiedAt: null,
      createdAt: DateTime.utc(2026),
    ),
  );
  @override
  Future<void> registerDevice({
    required String deviceId,
    required String deviceName,
    required String platform,
    String? expectedSessionToken,
  }) async {}

  final meResult = Completer<UserDto>();
  @override
  Future<UserDto> me() {
    meEntered.complete();
    return meResult.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TokenStorage token;
  late ProviderContainer container;
  late _Auth auth;
  late _Backend backend;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'verstro_jwt_v1': 'session-a',
      'verstro_email_v1': 'owner@example.test',
    });
    token = TokenStorage(await SharedPreferences.getInstance());
    backend = _Backend(token);
    auth = _Auth();
    container = ProviderContainer(
      overrides: [
        authNotifierProvider.overrideWith(() => auth),
        tokenStorageProvider.overrideWith((ref) async => token),
        backendApiProvider.overrideWith((ref) async => backend),
      ],
    );
    await container.read(authNotifierProvider.future);
  });
  tearDown(() => container.dispose());

  test('late sign-out must not erase a newer signed-in session', () async {
    final pending = auth.logout();
    await auth.entered.future;
    await token.setToken('session-b');
    auth.signedInAs(2);
    auth.released.complete();
    await pending;
    expect(await token.getToken(), 'session-b');
    expect(container.read(authNotifierProvider).value?.user?.id, 2);
  });

  test(
    'new login with the same user and token supersedes a pending sign out',
    () async {
      final pending = auth.logout();
      await auth.entered.future;
      await auth.login(email: 'owner@example.test', password: 'synthetic');
      expect(container.read(authNotifierProvider).value?.user?.id, 1);
      expect(await token.getToken(), 'session-a');
      auth.released.complete();
      await pending;
      expect(container.read(authNotifierProvider).value?.user?.id, 1);
      expect(await token.getToken(), 'session-a');
    },
  );

  test('a new token saved before auth publication is also preserved', () async {
    final pending = auth.logout();
    await auth.entered.future;
    await token.setToken('session-b');
    auth.released.complete();
    await pending;
    expect(await token.getToken(), 'session-b');
    expect(container.read(authNotifierProvider).value?.user?.id, 1);
  });

  test(
    'an expired empty credential still reaches sign in and keeps email',
    () async {
      await token.clearToken();
      final pending = auth.logout();
      await auth.entered.future;
      auth.released.complete();
      await pending;
      expect(await token.getToken(), isNull);
      expect(container.read(authNotifierProvider).value?.isLoggedIn, isFalse);
      expect(await token.getEmail(), 'owner@example.test');
    },
  );

  test(
    'metadata refresh in the same session does not cancel sign out',
    () async {
      final pending = auth.logout();
      await auth.entered.future;
      auth.refreshMetadata();
      auth.released.complete();
      await pending;
      expect(await token.getToken(), isNull);
      expect(container.read(authNotifierProvider).value?.isLoggedIn, isFalse);
    },
  );

  test('late me response cannot resurrect the signed-out session', () async {
    final refreshing = auth.refreshUser();
    await backend.meEntered.future;
    final pending = auth.logout();
    await auth.entered.future;
    auth.released.complete();
    await pending;
    backend.meResult.complete(auth.user(1).user!);
    await refreshing;
    expect(await token.getToken(), isNull);
    expect(container.read(authNotifierProvider).value?.isLoggedIn, isFalse);
  });

  test('disposed old auth owner cannot mutate a later credential', () async {
    final pending = auth.logout();
    await auth.entered.future;
    container.dispose();
    await token.setToken('session-b');
    auth.released.complete();
    await pending;
    expect(await token.getToken(), 'session-b');
  });
}
