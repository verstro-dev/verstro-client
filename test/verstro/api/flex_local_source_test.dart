import 'package:fl_clash/common/app_localizations.dart';
import 'dart:async';
import 'package:dio/dio.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DelayedFlexToken extends TokenStorage {
  DelayedFlexToken(super.prefs);
  final readStarted = Completer<void>(), resume = Completer<void>();
  @override
  Future<String?> getToken() async {
    if (!readStarted.isCompleted) {
      readStarted.complete();
      await resume.future;
    }
    return super.getToken();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadAppLocalizations(const Locale('zh', 'CN')));
  test('旧凭据CAS清除不会清除已经开始写入的新登录', () async {
    SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
    final token = TokenStorage(await SharedPreferences.getInstance());
    final login = token.setToken('session-b');
    expect(await token.clearTokenIfMatches('session-a'), isFalse);
    await login;
    expect(token.matchesToken('session-b'), isTrue);
    expect(await token.clearTokenIfMatches('session-b'), isTrue);
    expect(await token.getToken(), isNull);
  });
  test('读取token期间切公网，预览请求零发送', () async {
    SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
    final token = DelayedFlexToken(await SharedPreferences.getInstance());
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080/api/billing'));
    final api = BackendApi(
      baseUrl: dio.options.baseUrl,
      token: token,
      dio: dio,
    );
    var sent = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          sent++;
          h.resolve(Response(requestOptions: o, statusCode: 200, data: {}));
        },
      ),
    );
    final pending = api.readFlexLocalPreview();
    await token.readStarted.future;
    api.baseUrl = 'https://api.verstro.com/api/billing';
    token.resume.complete();
    expect(await pending, isNull);
    expect(sent, 0);
    dio.close();
  });
  test('默认/公网来源拒绝；回环沿用会话，失败报价不吞canonical', () async {
    SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
    final token = TokenStorage(await SharedPreferences.getInstance());
    final dio = Dio(
      BaseOptions(baseUrl: 'https://api.verstro.com/api/billing'),
    );
    final api = BackendApi(
      baseUrl: 'https://api.verstro.com/api/billing',
      token: token,
      dio: dio,
    );
    var calls = 0;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          calls++;
          expect(o.headers['Authorization'], 'Bearer session-a');
          h.resolve(
            Response(
              requestOptions: o,
              statusCode: o.path.endsWith('/quote') ? 403 : 200,
              data: o.path.endsWith('/quote')
                  ? {'code': 'flex_direct_ineligible'}
                  : {'schema_version': 1},
            ),
          );
        },
      ),
    );
    expect(await api.readFlexLocalPreview(), isNull);
    expect(calls, 0);
    for (final base in [
      'http://127.0.0.1:8080/api/billing',
      'http://127.0.0.1:8080/api/billing/',
    ]) {
      api.baseUrl = base;
      final data = await api.readFlexLocalPreview();
      expect(data?.quote, isNull);
      expect(data?.canonical?['schema_version'], 1);
    }
    expect(calls, 6);
    dio.close();
  });
  test('晚到401不清新会话；晚到成功不恢复旧数据', () async {
    for (final code in [200, 401]) {
      SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
      final token = TokenStorage(await SharedPreferences.getInstance());
      final dio = Dio(
        BaseOptions(baseUrl: 'http://localhost:8080/api/billing'),
      );
      final api = BackendApi(
        baseUrl: dio.options.baseUrl,
        token: token,
        dio: dio,
      );
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, h) async {
            await token.setToken('session-b');
            h.resolve(
              Response(
                requestOptions: o,
                statusCode: code,
                data: {'schema_version': 1},
              ),
            );
          },
        ),
      );
      expect(await api.readFlexLocalPreview(), isNull);
      expect(await token.getToken(), 'session-b');
      dio.close();
    }
  });
  test('历史游标仅进本人orders，坏游标零请求', () async {
    SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
    final token = TokenStorage(await SharedPreferences.getInstance());
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost:8080/api/billing'));
    final api = BackendApi(
      baseUrl: dio.options.baseUrl,
      token: token,
      dio: dio,
    );
    final paths = <String>[];
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (o, h) {
          paths.add(o.uri.path + (o.uri.hasQuery ? '?${o.uri.query}' : ''));
          h.resolve(
            Response(
              requestOptions: o,
              statusCode: 200,
              data: {'schema_version': 1},
            ),
          );
        },
      ),
    );
    for (final bad in ['0', '07', '-1', '9223372036854775808', '7&user_id=2']) {
      expect(await api.readFlexLocalPreview(afterID: bad), isNull);
    }
    expect(paths, isEmpty);
    final result = await api.readFlexLocalPreview(afterID: '9007199254740993');
    expect(result?.orders?['schema_version'], 1);
    expect(
      paths,
      contains('/api/billing/v2/flex/orders?after_id=9007199254740993'),
    );
    expect(paths.length, 3);
    dio.close();
  });
}
