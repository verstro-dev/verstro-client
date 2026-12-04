// 设备身份：系统标识仅在本机读取，经应用命名空间 SHA-256 后上报。
// 不以名称/型号合并；重置系统、用户或签名可能改变身份。

import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceIdentity {
  static const _iosStorage = FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  final String _platform;
  Future<String>? _resolved;

  DeviceIdentity({String? platform}) : _platform = platform ?? platformName();

  /// 单实例合并并发读取；失败不缓存，允许下次重试。
  Future<String> getOrCreateDeviceId() =>
      _resolved ??= _resolve().onError<Object>((error, stack) {
        _resolved = null;
        Error.throwWithStackTrace(error, stack);
      });

  Future<String> _resolve() async {
    // 不能从可跨设备备份的偏好文件取身份，也不能据旧安装 ID 自动合并。
    // 系统服务不可用时跳过本次登记，而不是制造随机设备或使用另一台机的缓存。
    final raw = (await _readSystemIdentity())?.trim().toLowerCase();
    if (raw == null ||
        raw.isEmpty ||
        raw == 'unknown' ||
        raw == 'null' ||
        raw == '9774d56d682e549c' ||
        RegExp(r'^[0\-{}]+$').hasMatch(raw)) {
      throw StateError('系统设备身份暂不可用');
    }
    final digest = sha256.convert(
      utf8.encode('verstro:device:v2:$_platform:$raw'),
    );
    return 'v2_$digest';
  }

  Future<String?> _readSystemIdentity() async {
    if (_platform == 'android') {
      // device_info_plus 的 Android id 是 Build.ID，不是设备唯一身份。
      return const MethodChannel(
        'com.follow.clash/app',
      ).invokeMethod<String>('getAndroidId');
    }
    final info = DeviceInfoPlugin();
    if (_platform == 'macos') return (await info.macOsInfo).systemGUID;
    if (_platform == 'windows') return (await info.windowsInfo).deviceId;
    if (_platform == 'linux') return (await info.linuxInfo).machineId;
    if (_platform == 'ios') {
      // 不用卸载全部同厂商应用后会改变的 identifierForVendor。
      // Keychain 通常跨重装保留，但系统抹除/Keychain 丢失不在保证内。
      const key = 'verstro_device_seed_v2';
      final saved = await _iosStorage.read(key: key);
      if (saved != null && saved.isNotEmpty) return saved;
      final seed = generateDeviceId();
      await _iosStorage.write(key: key, value: seed);
      return seed;
    }
    return null;
  }

  /// 生成 16 字节随机 device_id, 32 位小写 hex.
  static String generateDeviceId() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// 当前平台名, 与 billing 期望对齐 (ios/android/macos/windows/linux).
  static String platformName() => Platform.operatingSystem;

  /// 设备显示名 (best-effort). 插件不可用 / 平台异常时退回平台名, 绝不抛.
  static Future<String> resolveDeviceName() async {
    try {
      final info = DeviceInfoPlugin();
      if (Platform.isIOS) return (await info.iosInfo).name;
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        return '${a.brand} ${a.model}'.trim();
      }
      if (Platform.isMacOS) return (await info.macOsInfo).computerName;
      if (Platform.isWindows) return (await info.windowsInfo).computerName;
      if (Platform.isLinux) return (await info.linuxInfo).name;
    } catch (_) {
      // 插件未注册 (如单测) / 平台异常: 退回平台名
    }
    return Platform.operatingSystem;
  }
}
