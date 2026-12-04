import 'package:fl_clash/common/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/api_exceptions.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => loadAppLocalizations(const Locale('zh', 'CN')));

  test('登记仅上报规范 ID，不携带无硬件关联的旧安装 ID', () async {
    SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-a'});
    final token = TokenStorage(await SharedPreferences.getInstance());
    final dio = Dio();
    final api = BackendApi(
      baseUrl: 'https://example.test',
      token: token,
      dio: dio,
    );
    RequestOptions? sent;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          sent = options;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'ok': true},
            ),
          );
        },
      ),
    );
    await api.registerDevice(
      deviceId: 'v2_canonical',
      deviceName: '同名手机',
      platform: 'android',
      expectedSessionToken: 'session-a',
    );
    expect(sent?.path, '/v1/devices/register');
    expect(sent?.headers['Authorization'], 'Bearer session-a');
    expect(sent?.data, {
      'device_id': 'v2_canonical',
      'device_name': '同名手机',
      'platform': 'android',
    });
    dio.close();
  });

  test('异步读取身份期间切换账户，拒绝把旧请求发给新账户', () async {
    SharedPreferences.setMockInitialValues({'verstro_jwt_v1': 'session-b'});
    final token = TokenStorage(await SharedPreferences.getInstance());
    final dio = Dio();
    final api = BackendApi(
      baseUrl: 'https://example.test',
      token: token,
      dio: dio,
    );
    var sent = false;
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          sent = true;
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {'ok': true},
            ),
          );
        },
      ),
    );
    await expectLater(
      api.registerDevice(
        deviceId: 'v2_canonical',
        deviceName: 'phone',
        platform: 'android',
        expectedSessionToken: 'session-a',
      ),
      throwsA(isA<NetworkException>()),
    );
    expect(sent, isFalse);
    expect(await token.getToken(), 'session-b');
    dio.close();
  });
}
