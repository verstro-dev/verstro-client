import 'dart:io';

import 'package:code_assets/code_assets.dart';
import 'package:flutter_rust_bridge_hooks/flutter_rust_bridge_hooks.dart';
import 'package:setup_hooks/setup_hooks.dart';

void main(List<String> args) async {
  await build(args, (input, output) async {
    if (input.userDefines['build_assets'] == false) {
      stdout.writeln('Skipping the Rust build: user-define build_assets=false');
      return;
    }
    await FlutterRustBridgeNativeAssetsBuilder(
      cratePath: _cratePath,
      extraCargoEnvironmentVariables: {
        ..._bindgenEnvironment(input),
        ..._trimmedPathEnvironment(input),
      },
    ).run(input: input, output: output);
  });
}

const _cratePath = 'rust';

Map<String, String> _trimmedPathEnvironment(BuildInput input) {
  if (!input.config.buildCodeAssets) return const {};
  return trimmedPathEnvironment(
    checkoutDir: Directory.fromUri(input.packageRoot.resolve('../..')).path,
    toolchainDir: Directory.fromUri(input.packageRoot.resolve(_cratePath)).path,
    targetTriple: _targetTriple(input.config.code),
  );
}

String _targetTriple(CodeConfig code) {
  if (code.targetOS != OS.iOS) return rustTargetTriple(code);
  return switch (code.targetArchitecture) {
    Architecture.arm64 when code.iOS.targetSdk == IOSSdk.iPhoneSimulator =>
      'aarch64-apple-ios-sim',
    Architecture.arm64 => 'aarch64-apple-ios',
    Architecture.x64 => 'x86_64-apple-ios',
    final other => throw UnsupportedError('No iOS Rust target for $other'),
  };
}

// rquickjs runs bindgen on Android, which must load the NDK's libclang; Linux
// NDKs before r26 keep it under lib64, later ones and every macOS NDK under lib.
Map<String, String> _bindgenEnvironment(BuildInput input) {
  if (!input.config.buildCodeAssets) return const {};
  final code = input.config.code;
  if (code.targetOS == OS.iOS) return _iosBindgenEnvironment(code);
  if (code.targetOS != OS.android) return const {};
  final compiler = code.cCompiler?.compiler;
  if (compiler == null) {
    return const {};
  }
  final llvmRoot = File.fromUri(compiler).parent.parent;
  for (final name in const ['lib', 'lib64']) {
    final directory = Directory(
      '${llvmRoot.path}${Platform.pathSeparator}$name',
    );
    if (directory.existsSync() && directory.listSync().any(_isLibclang)) {
      return {'LIBCLANG_PATH': directory.path};
    }
  }
  throw StateError(
    'No libclang under ${llvmRoot.path} (lib or lib64); the NDK Flutter '
    'passed cannot run bindgen for rquickjs',
  );
}

Map<String, String> _iosBindgenEnvironment(CodeConfig code) {
  final sdk = code.iOS.targetSdk == IOSSdk.iPhoneSimulator
      ? 'iphonesimulator'
      : 'iphoneos';
  String xcode(List<String> args) {
    final result = Process.runSync('xcrun', ['--sdk', sdk, ...args]);
    if (result.exitCode != 0) {
      throw StateError(
        'xcrun could not find the $sdk toolchain: ${result.stderr}',
      );
    }
    return result.stdout.toString().trim();
  }

  final root = xcode(['--show-sdk-path']);
  final compiler = File(xcode(['--find', 'clang']));
  final library = '${compiler.parent.parent.path}/lib';
  final escaped = root.replaceAll(r'\', r'\\').replaceAll('"', r'\"');
  return {
    'SDKROOT': root,
    'LIBCLANG_PATH': library,
    'BINDGEN_EXTRA_CLANG_ARGS': '-isysroot "$escaped"',
  };
}

bool _isLibclang(FileSystemEntity entity) {
  return entity.path.split(Platform.pathSeparator).last.startsWith('libclang.');
}
