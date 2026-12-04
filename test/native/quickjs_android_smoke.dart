// Standalone Android QA entrypoint. Does not initialize Verstro authentication,
// subscriptions, profiles, VPN or the normal application bootstrap.
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:rust_api/rust_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

void disposeRuntimeForQA({
  required void Function() dispose,
  required bool Function() isInitialized,
}) {
  dispose();
  if (isInitialized()) {
    throw StateError('Rust bridge stayed initialized after disposal');
  }
}

Future<String> checkBackgroundPlugins(ui.RootIsolateToken token) {
  return Isolate.run(() async {
    BackgroundIsolateBinaryMessenger.ensureInitialized(token);
    ui.DartPluginRegistrant.ensureInitialized();
    // Async preferences require the generated Dart platform registration.
    // Read one QA-owned unset key; never enumerate account preferences.
    await SharedPreferencesAsync().getBool('verstro_native_qa_unset');
    return (await PackageInfo.fromPlatform()).packageName;
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final report = <String, Object>{
    'test': 'quickjs-android-native',
    'pass': false,
  };
  try {
    if (!Platform.isAndroid) throw StateError('Android required');
    final pageSize = DynamicLibrary.open(
      'libc.so',
    ).lookupFunction<Int32 Function(), int Function()>('getpagesize')();
    report['page_size'] = pageSize;
    // Also exercise the actual Android loader for the packaged Go library.
    DynamicLibrary.open('libclash.so');
    report['clash_library_loaded'] = true;
    await RustLib.init();
    final profile = await evaluateScript(
      script:
          'function main(config) {'
          'config.mode="global"; config.note="节点"; return config; }',
      config: '{"proxies":[{"name":"SG"}]}',
    );
    if (profile != '{"proxies":[{"name":"SG"}],"mode":"global","note":"节点"}') {
      throw StateError('profile or UTF-8 mismatch: $profile');
    }
    report['profile_utf8'] = true;
    final promise = await evaluateScript(
      script:
          'function main() { return Promise.resolve(41).then(value => value + 1); }',
      config: '{}',
    ).timeout(const Duration(seconds: 10));
    if (promise != '42') {
      throw StateError('promise mismatch: $promise');
    }
    report['promise'] = true;
    var sawExpectedError = false;
    try {
      await evaluateScript(
        script:
            'function main() {'
            'globalThis.verstroQaRuntime = true; throw new Error("expected"); }',
        config: '{}',
      );
    } catch (error) {
      if (!error.toString().contains('expected')) rethrow;
      sawExpectedError = true;
    }
    if (!sawExpectedError) {
      throw StateError('exception mismatch');
    }
    report['exception'] = true;
    final freshRuntime = await evaluateScript(
      script:
          'function main() { return typeof globalThis.verstroQaRuntime === "undefined"; }',
      config: '{}',
    );
    if (freshRuntime != 'true') {
      throw StateError('QuickJS runtime leaked state across evaluations');
    }
    report['runtime_isolation'] = true;
    disposeRuntimeForQA(
      dispose: RustLib.dispose,
      isInitialized: () => isRustLibInitialized,
    );
    report['disposed'] = true;
    final rootToken = ui.RootIsolateToken.instance;
    if (rootToken == null ||
        await checkBackgroundPlugins(rootToken) != 'com.verstro.app.dev') {
      throw StateError('background plugin registration mismatch');
    }
    report['background_plugins'] = true;
    report['pass'] = pageSize == 16384;
  } catch (error) {
    report['error'] = '$error';
  } finally {
    if (isRustLibInitialized) {
      try {
        RustLib.dispose();
      } catch (error) {
        report['cleanup_error'] = '$error';
      }
    }
  }
  final text = const JsonEncoder.withIndent('  ').convert(report);
  runApp(
    WidgetsApp(
      color: const Color(0xffffffff),
      textStyle: const TextStyle(color: Color(0xff16293f)),
      builder: (context, _) => ColoredBox(
        color: const Color(0xffffffff),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Verstro Native Runtime QA'),
                Text(text, key: const ValueKey('native-runtime-report')),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
