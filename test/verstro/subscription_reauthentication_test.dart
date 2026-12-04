import 'package:fl_clash/common/app_localizations.dart';
import 'dart:async';

import 'package:fl_clash/verstro/api/api_exceptions.dart';
import 'package:fl_clash/verstro/api/api_models.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/orders_provider.dart';
import 'package:fl_clash/verstro/verstro_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Auth extends AuthNotifier {
  int logouts = 0;
  @override
  Future<AuthState> build() async => AuthState(
    user: UserDto(
      id: 82,
      email: 'owner@example.test',
      emailVerifiedAt: DateTime.utc(2026),
      createdAt: DateTime.utc(2026),
    ),
  );

  void switchUser() => state = AsyncData(
    AuthState(
      user: UserDto(
        id: 83,
        email: 'new@example.test',
        emailVerifiedAt: DateTime.utc(2026),
        createdAt: DateTime.utc(2026),
      ),
    ),
  );
  @override
  Future<void> logout() async {
    logouts++;
  }
}

void main() {
  setUpAll(() => loadAppLocalizations(const Locale('zh', 'CN')));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final error in [
    const TokenInvalidException(),
    const TokenExpiredException(),
    const UnauthorizedException(),
  ]) {
    testWidgets(
      '${error.code} offers sign in instead of repeating a dead token',
      (tester) async {
        final auth = _Auth();
        await tester.pumpWidget(
          ProviderScope(
            retry: (_, _) => null,
            overrides: [
              authNotifierProvider.overrideWith(() => auth),
              subscriptionProvider.overrideWith((ref) async => throw error),
            ],
            child: const VerstroGate(child: SizedBox.shrink()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('登录'), findsOneWidget);
        expect(find.text('重试'), findsNothing);
        expect(find.textContaining('BackendException('), findsNothing);
        await tester.tap(find.text('登录'));
        expect(auth.logouts, 1);
      },
    );
  }

  testWidgets('a captured old error button cannot sign out the new owner', (
    tester,
  ) async {
    final auth = _Auth();
    final next = Completer<SubscriptionDto>();
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authNotifierProvider.overrideWith(() => auth),
          subscriptionProvider.overrideWith((ref) async {
            final owner = await ref.watch(authNotifierProvider.future);
            if (owner.user?.id == 82) throw const TokenInvalidException();
            return next.future;
          }),
        ],
        child: const VerstroGate(child: SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    final oldAction = tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, '登录'))
        .onPressed!;
    auth.switchUser();
    await tester.pump();
    oldAction();
    await tester.pump();
    expect(auth.logouts, 0);
  });

  testWidgets('transport failure stays retryable and does not sign out', (
    tester,
  ) async {
    final auth = _Auth();
    var reads = 0;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authNotifierProvider.overrideWith(() => auth),
          subscriptionProvider.overrideWith((ref) async {
            reads++;
            throw const NetworkException('Connection unavailable');
          }),
        ],
        child: const VerstroGate(child: SizedBox.shrink()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('重试'), findsOneWidget);
    expect(find.text('登录'), findsNothing);
    expect(find.textContaining('BackendException('), findsNothing);
    await tester.tap(find.text('重试'));
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(auth.logouts, 0);
  });
}
