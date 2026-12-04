import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'desktop/model.dart';
import 'interface.dart';
import 'method.dart';
import 'spill.dart';

/// The iOS app controls sing-box through the packet tunnel extension.
final class CoreExtension extends CoreHandlerInterface {
  CoreExtension({
    MethodChannel channel = const MethodChannel('com.verstro.app/vpn'),
  }) : _channel = channel;

  final MethodChannel _channel;
  Future<void> _transition = Future<void>.value();
  Future<CoreLifecycleResult>? _closing;
  int _revision = 0;
  bool _prepared = false;
  bool _initialized = false;
  String? _config;

  Future<CoreLifecycleResult> _enqueue(
    Future<CoreLifecycleOutcome> Function() operation,
  ) {
    final revision = ++_revision;
    final result = _transition.then((_) async {
      final outcome = revision == _revision
          ? await operation()
          : CoreLifecycleOutcome.superseded;
      return CoreLifecycleResult(
        revision: revision,
        outcome: revision == _revision
            ? outcome
            : CoreLifecycleOutcome.superseded,
      );
    });
    _transition = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<CoreLifecycleOutcome> _prepare() async {
    if (_prepared) return CoreLifecycleOutcome.coalesced;
    await _requireAcknowledgement('init');
    _prepared = true;
    return CoreLifecycleOutcome.applied;
  }

  Future<CoreLifecycleOutcome> _stop() async {
    if (!_prepared) return CoreLifecycleOutcome.coalesced;
    await _requireAcknowledgement('stop');
    _prepared = false;
    _initialized = false;
    _config = null;
    return CoreLifecycleOutcome.applied;
  }

  @override
  Future<CoreLifecycleResult> start() {
    if (_closing != null) return Future.error(StateError('Core is closed'));
    return _enqueue(_prepare);
  }

  @override
  Future<CoreLifecycleResult> restart() {
    if (_closing != null) return Future.error(StateError('Core is closed'));
    return _enqueue(() async {
      await _stop();
      return _prepare();
    });
  }

  @override
  Future<CoreLifecycleResult> stop() => _closing ?? _enqueue(_stop);

  @override
  Future<CoreLifecycleResult> close() => _closing ??= _enqueue(_stop);

  /// Applies the current profile as sing-box JSON. The packet tunnel owns the
  /// active config, and the app sends it the raw profile before starting.
  Future<void> setProfileConfig(String? config) async {
    if (config == _config) return;
    if (config == null) {
      _config = null;
      return;
    }
    final issue = await _validate(config);
    if (issue != null) {
      throw CoreMethodException(code: 'config_rejected', message: issue);
    }
    // When the tunnel is idle, this only changes the next start's config.
    final reloaded = await _native<bool>('reload', {
      'config': config,
    }).timeout(const Duration(seconds: 45));
    if (reloaded == null) {
      throw const CoreMethodException(
        code: 'no_response',
        message: 'The iOS VPN did not acknowledge the config',
      );
    }
    _config = config;
  }

  Future<DateTime?> getRunTime() async {
    final millis = await _native<int>('connectedSince');
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    if (_closing != null) {
      throw const CoreMethodException(
        code: 'core_unavailable',
        message: 'iOS core is closed',
      );
    }
    final fields = arguments as Map? ?? const {};
    final result = await _invoke(
      method,
      fields,
    ).timeout(timeout ?? const Duration(seconds: 45));
    return model == null ? result : model(result);
  }

  Future<Object?> _invoke(CoreMethod method, Map fields) async {
    switch (method) {
      case CoreMethod.coreInit:
        await _prepare();
        _initialized = true;
        return null;
      case CoreMethod.coreInitialized:
        return _initialized;
      case CoreMethod.coreTunRuntime:
      case CoreMethod.probeOwned:
        return null;
      case CoreMethod.coreMemory:
        return {'rss': await _native<int>('getMemory') ?? 0};
      case CoreMethod.configUpdate:
      case CoreMethod.profileClearEffect:
        // Mihomo settings and effect files are not used by the iOS profile.
        return null;
      case CoreMethod.configValidate:
        return _validate(await File(fields['path'] as String).readAsString());
      case CoreMethod.configRead:
        return jsonDecode(await File(fields['path'] as String).readAsString());
      case CoreMethod.listenerStart:
        final config = _config;
        if (config == null) {
          throw const CoreMethodException(
            code: 'config_rejected',
            message: 'Select a sing-box profile before starting the iOS VPN',
          );
        }
        await _requireAcknowledgement('start', {'config': config});
        return null;
      case CoreMethod.listenerStop:
        await _requireAcknowledgement('stop');
        return null;
      case CoreMethod.proxyList:
        return _readJson('getProxies', {'proxies': {}, 'all': []});
      case CoreMethod.proxySelect:
        try {
          await _requireAcknowledgement('selectOutbound', {
            'group': fields['group-name'],
            'tag': fields['proxy-name'],
          });
          return {'changed': true, 'message': ''};
        } on CoreMethodException catch (error) {
          if (error.isCoreUnavailable) rethrow;
          return {'changed': false, 'message': error.message};
        }
      case CoreMethod.proxyTestDelay:
        final raw = await _native<String>('testDelay', fields);
        if (raw == null) return null;
        final result = jsonDecode(raw) as Map<String, dynamic>;
        if (result['value'] == 0) result['value'] = -1;
        return result;
      case CoreMethod.trafficCurrent:
        return _readJson('getTraffic', {'up': 0, 'down': 0});
      case CoreMethod.trafficTotal:
        return _readJson('getTotalTraffic', {'up': 0, 'down': 0});
      case CoreMethod.providerList:
        return [];
      case CoreMethod.providerGet:
        return null;
      case CoreMethod.connectionCloseAll:
      case CoreMethod.connectionReset:
        await _requireAcknowledgement('closeConnections');
        return null;
      case CoreMethod.connectionClose:
        await _requireAcknowledgement('closeConnection', {'id': fields['id']});
        return null;
      default:
        throw CoreMethodException(
          code: 'not_implemented',
          message: '${method.wireName} is unavailable in the iOS core',
        );
    }
  }

  Future<String?> _validate(String config) =>
      _native<String>('validate', {'config': config});

  Future<Object?> _readJson(String name, Object fallback) async {
    final raw = await _native<String>(name);
    return raw == null ? fallback : jsonDecode(raw);
  }

  Future<void> _requireAcknowledgement(String name, [Object? arguments]) async {
    if (await _native<bool>(name, arguments) != true) {
      throw CoreMethodException(
        code: 'core_error',
        message: 'The iOS VPN did not acknowledge $name',
      );
    }
  }

  Future<T?> _native<T>(String name, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(name, arguments);
    } on PlatformException catch (error) {
      throw CoreMethodException(
        code: error.code,
        message: error.message ?? 'The iOS VPN call $name failed',
      );
    } on MissingPluginException {
      throw const CoreMethodException(
        code: 'core_unavailable',
        message: 'The iOS VPN channel is unavailable',
      );
    }
  }
}

final coreExtension = Platform.isIOS ? CoreExtension() : null;
