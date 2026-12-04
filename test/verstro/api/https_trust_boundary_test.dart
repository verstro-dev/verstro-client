import 'package:fl_clash/common/app_localizations.dart';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:fl_clash/common/http.dart';
import 'package:fl_clash/verstro/api/backend_api.dart';
import 'package:fl_clash/verstro/api/token_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FixtureTrust extends FlClashHttpOverrides {
  _FixtureTrust(super.container, this.trust);
  final SecurityContext trust;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context ?? trust);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SecurityContext serverContext;
  late File certificate;

  setUpAll(() async {
    await loadAppLocalizations(const Locale('zh', 'CN'));
    // Generated test-only key stays in the ignored evidence directory. Never
    // embed a private key, read real credentials, or contact a public endpoint.
    final root = Directory('../.local-evidence/flex-20261022-client196');
    await root.create(recursive: true);
    final fixture = await root.createTemp('tls-loopback-');
    await Process.run('/bin/chmod', ['700', fixture.path]);
    final config = File('${fixture.path}/openssl.cnf');
    await config.writeAsString('''
[req]
prompt = no
distinguished_name = subject
x509_extensions = extensions
[subject]
CN = localhost
[extensions]
basicConstraints = critical,CA:TRUE
keyUsage = critical,keyCertSign,digitalSignature,keyEncipherment
extendedKeyUsage = serverAuth
subjectAltName = DNS:localhost
''');
    certificate = File('${fixture.path}/certificate.pem');
    final key = File('${fixture.path}/fixture-key.pem');
    final generated = await Process.run('/usr/bin/openssl', [
      'req',
      '-x509',
      '-newkey',
      'rsa:2048',
      '-nodes',
      '-days',
      '1',
      '-config',
      config.path,
      '-keyout',
      key.path,
      '-out',
      certificate.path,
    ]);
    expect(generated.exitCode, 0, reason: 'local fixture generation failed');
    serverContext = SecurityContext()
      ..useCertificateChain(certificate.path)
      ..usePrivateKey(key.path);
  });

  Future<void> checkLogin({
    required bool trusted,
    required bool wrongHost,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final token = TokenStorage(await SharedPreferences.getInstance());
    final server = await HttpServer.bindSecure(
      InternetAddress.loopbackIPv4,
      0,
      serverContext,
    );
    var requests = 0;
    final listener = server.listen((request) async {
      requests++;
      await request.drain<void>();
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'access_token': 'synthetic-loopback-session',
          'user': {
            'id': 1,
            'email': 'fixture@example.invalid',
            'created_at': '2026-10-22T00:00:00Z',
          },
        }),
      );
      await request.response.close();
    }, onError: (Object _) {});
    final baseUrl =
        'https://${wrongHost ? '127.0.0.1' : 'localhost'}:${server.port}';
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 3),
        receiveTimeout: const Duration(seconds: 3),
      ),
    );
    Object? transportError;
    Object? loginError;
    final container = ProviderContainer.test();
    final override = trusted
        ? _FixtureTrust(
            container,
            SecurityContext(withTrustedRoots: false)
              ..setTrustedCertificates(certificate.path),
          )
        : FlClashHttpOverrides(container);
    try {
      await HttpOverrides.runWithHttpOverrides(() async {
        final api = BackendApi(baseUrl: baseUrl, token: token, dio: dio);
        dio.interceptors.add(
          InterceptorsWrapper(
            onError: (error, handler) {
              transportError = error.error;
              handler.next(error);
            },
          ),
        );
        try {
          await api.login(
            email: 'fixture@example.invalid',
            password: 'synthetic-loopback-only',
          );
        } catch (error) {
          loginError = error;
        }
      }, override);
      if (trusted && !wrongHost) {
        expect(loginError, isNull);
        expect(requests, 1);
        expect(await token.getToken(), 'synthetic-loopback-session');
      } else {
        expect(
          requests,
          0,
          reason: 'invalid TLS must stop before login HTTP bytes',
        );
        expect(transportError, isA<HandshakeException>());
        expect(loginError, isNotNull);
        expect(await token.getToken(), isNull);
      }
    } finally {
      dio.close(force: true);
      await server.close(force: true);
      await listener.cancel();
    }
  }

  test(
    '实际Backend直连仍拒绝未受信CA，登录HTTP不发出',
    () => checkLogin(trusted: false, wrongHost: false),
  );
  test(
    '显式受信且名称匹配的TLS仍能实际登录',
    () => checkLogin(trusted: true, wrongHost: false),
  );
  test(
    '显式受信CA仍拒绝错误主机名，登录HTTP不发出',
    () => checkLogin(trusted: true, wrongHost: true),
  );
}
