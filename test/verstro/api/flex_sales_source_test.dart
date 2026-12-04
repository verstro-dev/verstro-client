import 'package:fl_clash/common/app_localizations.dart';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DelayedToken extends TokenStorage {
  DelayedToken(super.prefs);
  int reads = 0;
  final started = Completer<void>(), release = Completer<void>();
  @override
  Future<String?> getToken() async {
    if (++reads == 2) {
      started.complete();
      await release.future;
    }
    return super.getToken();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadAppLocalizations(const Locale('zh', 'CN')));
  for (final code in [200, 401]) {
    test(
      'sale late $code cannot return invoice or erase a new login',
      () async {
        SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
        final storage = TokenStorage(await SharedPreferences.getInstance());
        final dio = Dio(
          BaseOptions(
            baseUrl: 'https://api.example.test/api/billing',
            validateStatus: (_) => true,
          ),
        );
        final api = BackendApi(
          baseUrl: dio.options.baseUrl,
          token: storage,
          dio: dio,
        );
        final start = Completer<void>(), release = Completer<void>();
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) async {
              expect(o.followRedirects, false);
              expect(o.headers['Authorization'], 'Bearer session-a');
              start.complete();
              await release.future;
              h.resolve(
                Response(
                  requestOptions: o,
                  statusCode: code,
                  data: code == 401 ? {'code': 'invalid_token'} : {},
                ),
              );
            },
          ),
        );
        final result = api.createFlexPurchase({
          'idempotency_key': 'test',
        }, current: () => true);
        final check = expectLater(result, throwsA(anything));
        await start.future;
        await storage.setToken('session-b');
        release.complete();
        await check;
        expect(await storage.getToken(), 'session-b');
      },
    );
  }
  for (final change in ['scope', 'base', 'session']) {
    test(
      'sale $change drift while reading credentials prevents dispatch',
      () async {
        SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
        final storage = DelayedToken(await SharedPreferences.getInstance()),
            dio = Dio(
              BaseOptions(baseUrl: 'https://api.example.test/api/billing'),
            );
        final api = BackendApi(
          baseUrl: dio.options.baseUrl,
          token: storage,
          dio: dio,
        );
        var current = true, calls = 0;
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (o, h) {
              calls++;
              h.resolve(Response(requestOptions: o, statusCode: 200, data: {}));
            },
          ),
        );
        final result = api.createFlexPurchase({
          'idempotency_key': 'test',
        }, current: () => current);
        final check = expectLater(result, throwsA(anything));
        await storage.started.future;
        if (change == 'scope') {
          current = false;
        } else if (change == 'base') {
          api.baseUrl = 'https://other.example.test/api/billing';
        } else {
          await storage.setToken('session-b');
        }
        storage.release.complete();
        await check;
        expect(calls, 0);
      },
    );
  }
}
