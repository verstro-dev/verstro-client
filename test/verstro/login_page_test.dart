import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/verstro/pages/login_page.dart';
import 'package:fl_clash/verstro/providers/auth_provider.dart';
import 'package:fl_clash/verstro/providers/backend_api_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedOut extends AuthNotifier {
  @override
  Future<AuthState> build() async => const AuthState();
}

void main() {
  test('a signed-out session opens without resolving a backend', () async {
    SharedPreferences.setMockInitialValues({});
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        backendApiProvider.overrideWith((ref) async {
          fail('The backend should be resolved on submit, not before sign-in');
        }),
      ],
    );
    addTearDown(container.dispose);

    final session = await container.read(authNotifierProvider.future);
    expect(session.isLoggedIn, isFalse);
  });

  for (final brightness in Brightness.values) {
    testWidgets('login works on a narrow screen in $brightness', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      await loadAppLocalizations(const Locale('en'));
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 560);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [authNotifierProvider.overrideWith(_SignedOut.new)],
          child: MaterialApp(
            theme: ThemeData(brightness: brightness),
            localizationsDelegates: const [AppLocalizations.delegate],
            home: const VerstroLoginPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final password = find.descendant(
        of: find.byKey(const Key('login_password_field')),
        matching: find.byType(TextField),
      );
      expect(tester.widget<TextField>(password).obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(password).obscureText, isFalse);
      expect(find.byTooltip('Hide password'), findsOneWidget);

      final submit = find.byKey(const Key('login_submit_button'));
      await tester.ensureVisible(submit);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text(appLocalizations.vAuthEmailRequired), findsOneWidget);
      expect(find.text(appLocalizations.vAuthPasswordRequired), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
