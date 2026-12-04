import 'package:fl_clash/common/app_localizations.dart';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadAppLocalizations(const Locale('zh', 'CN')));
  for (final status in [200, 401]) {
    test('普通订阅读取迟到$status不清新会话或返回旧连接资料', () async {
      SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
      final token = TokenStorage(await SharedPreferences.getInstance());
      final dio = Dio(
        BaseOptions(baseUrl: 'https://api.example.test/api/billing'),
      );
      final api = BackendApi(
        baseUrl: dio.options.baseUrl,
        token: token,
        dio: dio,
      );
      final started = Completer<void>(), release = Completer<void>();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) async {
            expect(o.headers['Authorization'], 'Bearer session-a');
            started.complete();
            await release.future;
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: status,
                data: status == 401
                    ? {'code': 'invalid_token'}
                    : {
                        'has_subscription': true,
                        'subscription_url': 'old-private-link',
                      },
              ),
            );
          },
        ),
      );
      final result = api.getSubscription();
      final check = expectLater(result, throwsA(anything));
      await started.future;
      await token.setToken('session-b');
      release.complete();
      await check;
      expect(await token.getToken(), 'session-b');
      dio.close();
    });
  }
  for (final status in [200, 401]) {
    test('Flex恢复分页迟到$status不能清除当前会话', () async {
      SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
      final token = TokenStorage(await SharedPreferences.getInstance());
      final dio = Dio(
        BaseOptions(baseUrl: 'https://api.example.test/api/billing'),
      );
      final api = BackendApi(
        baseUrl: dio.options.baseUrl,
        token: token,
        dio: dio,
      );
      var current = true, calls = 0;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) {
            calls++;
            expect(o.uri.path, '/api/billing/v2/flex/orders');
            expect(o.uri.query, 'after_id=9007199254740993');
            expect(o.headers['Cache-Control'], 'no-store');
            current = false;
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: status,
                data: {'code': 'invalid_token'},
              ),
            );
          },
        ),
      );
      for (final bad in ['0', '07', '9223372036854775808', '7&user_id=2']) {
        await expectLater(
          api.getFlexOrderHistory(afterID: bad),
          throwsFormatException,
        );
      }
      expect(calls, 0);
      await expectLater(
        api.getFlexOrderHistory(
          afterID: '9007199254740993',
          current: () => current,
        ),
        throwsA(anything),
      );
      expect(await token.getToken(), 'session-a');
      expect(calls, 1);
      dio.close();
    });
  }
}
