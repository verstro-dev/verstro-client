// DeviceIdentity 纯逻辑测试 (T4.2, 见 docs/security/account-device-control.md)
//
// device_id 必须: 稳定 (同设备复用同值) + 唯一 (不同生成互不相同) + 格式固定.
// resolveDeviceName 依赖平台插件 channel, 不在单测覆盖 (靠 flutter analyze + 真机).

import 'package:fl_clash/verstro/api/device_identity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('系统设备身份', () {
    const channel = MethodChannel('dev.fluttercommunity.plus/device_info');
    var hardware = '7A09C578-FA46-4A65-B6B8-C7ACF1DB1252';
    setUp(() {
      hardware = '7A09C578-FA46-4A65-B6B8-C7ACF1DB1252';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (_) async => {
              'computerName': '同名电脑',
              'hostName': 'host',
              'arch': 'arm64',
              'model': 'MacBookPro',
              'modelName': 'MacBook Pro',
              'kernelVersion': '24',
              'osRelease': '24',
              'majorVersion': 15,
              'minorVersion': 0,
              'patchVersion': 0,
              'activeCPUs': 8,
              'memorySize': 16,
              'cpuFrequency': 0,
              'systemGUID': hardware,
            },
          );
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    Future<String> reinstall() async {
      SharedPreferences.setMockInitialValues({});
      return await DeviceIdentity(platform: 'macos').getOrCreateDeviceId();
    }

    test('清空安装数据后，同一系统身份仍只得到一个 ID', () async {
      final first = await reinstall();
      expect(await reinstall(), first);
      expect(first, isNot(contains(hardware)));
    });

    test('同名同型号但系统身份不同，不能合并', () async {
      final first = await reinstall();
      hardware = '8A09C578-FA46-4A65-B6B8-C7ACF1DB1252';
      expect(await reinstall(), isNot(first));
    });

    test('旧随机 ID 不可压过当前系统身份', () async {
      final canonical = await reinstall();
      SharedPreferences.setMockInitialValues({
        'verstro_device_id_v1': 'cafebabecafebabecafebabecafebabe',
      });
      expect(
        await DeviceIdentity(platform: 'macos').getOrCreateDeviceId(),
        canonical,
      );
    });
  });

  group('Android 重装身份', () {
    const channel = MethodChannel('com.follow.clash/app');
    var androidId = '1234567890abcdef';
    setUp(() {
      androidId = '1234567890abcdef';
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method != 'getAndroidId') throw MissingPluginException();
            return androidId;
          });
    });
    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    Future<String> resolve() async =>
        DeviceIdentity(platform: 'android').getOrCreateDeviceId();

    test('读取 Android ID 而不是型号，重装和重复登录保持一致', () async {
      SharedPreferences.setMockInitialValues({});
      final first = await resolve();
      SharedPreferences.setMockInitialValues({});
      expect(await resolve(), first);
      expect(first, startsWith('v2_'));
      expect(first, isNot(contains(androidId)));
      androidId = '2234567890abcdef';
      expect(await resolve(), isNot(first));
    });

    test('公共占位或系统读取失败，不创建随机记录或回用备份 ID', () async {
      SharedPreferences.setMockInitialValues({
        'verstro_device_id_v1': 'cafebabecafebabecafebabecafebabe',
        'verstro_device_id_v2': 'v2_backup_from_another_phone',
      });
      final identity = DeviceIdentity(platform: 'android');
      for (final invalid in ['9774d56d682e549c', '', '0000000000000000']) {
        androidId = invalid;
        await expectLater(identity.getOrCreateDeviceId(), throwsStateError);
      }
      // 同实例读取失败后可恢复，不永久缓存失败结果。
      androidId = '1234567890abcdef';
      expect(await identity.getOrCreateDeviceId(), startsWith('v2_'));
    });

    test('原生通道异常跳过登记，恢复后同实例可重试', () async {
      final identity = DeviceIdentity(platform: 'android');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (_) async => throw PlatformException(code: 'unavailable'),
          );
      await expectLater(
        identity.getOrCreateDeviceId(),
        throwsA(isA<PlatformException>()),
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (_) async => '1234567890abcdef');
      expect(await identity.getOrCreateDeviceId(), startsWith('v2_'));
    });

    test('不同手机恢复相同备份，不沿用备份中的身份', () async {
      androidId = '1234567890abcdef';
      final first = await resolve();
      SharedPreferences.setMockInitialValues({
        'verstro_device_id_v1': 'cafebabecafebabecafebabecafebabe',
        'verstro_device_id_v2': first,
      });
      androidId = '2234567890abcdef';
      expect(await resolve(), isNot(first));
    });

    test('并发读取使用同一身份', () async {
      final identity = DeviceIdentity(platform: 'android');
      final ids = await Future.wait(
        List.generate(20, (_) => identity.getOrCreateDeviceId()),
      );
      expect(ids.toSet(), hasLength(1));
    });
  });

  group('iOS Keychain 身份边界', () {
    test('偏好数据清空而 Keychain 保留时，重装仍复用身份', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final first = await DeviceIdentity(platform: 'ios').getOrCreateDeviceId();
      SharedPreferences.setMockInitialValues({});
      final next = await DeviceIdentity(platform: 'ios').getOrCreateDeviceId();
      expect(next, first);
      expect(first, startsWith('v2_'));
    });

    test('Keychain 清除后不使用另一台机恢复的旧偏好身份', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final first = await DeviceIdentity(platform: 'ios').getOrCreateDeviceId();
      SharedPreferences.setMockInitialValues({'verstro_device_id_v2': first});
      FlutterSecureStorage.setMockInitialValues({});
      expect(
        await DeviceIdentity(platform: 'ios').getOrCreateDeviceId(),
        isNot(first),
      );
    });
  });

  group('DeviceIdentity.generateDeviceId', () {
    test('返回 32 位小写 hex (16 字节)', () {
      final id = DeviceIdentity.generateDeviceId();
      expect(id, hasLength(32));
      expect(RegExp(r'^[0-9a-f]{32}$').hasMatch(id), isTrue);
    });

    test('多次生成互不相同 (随机性)', () {
      final ids = {
        for (var i = 0; i < 50; i++) DeviceIdentity.generateDeviceId(),
      };
      expect(ids.length, 50); // 50 次全不同
    });
  });
}
