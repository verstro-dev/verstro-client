import 'dart:async';
import 'dart:math' show min;
import 'connection_truth.dart';
import 'probe_protocol.dart';

/// 后续原生transport的唯一资源合同：close须终止请求及原始流，并等待资源收口。
/// 原始HTTP流不传入适配器，只向ProbeBody投递解压后的chunk/finish/fail。
/// 实现须独立严格TLS、系统路由、按族解析/连接且遵守两个绝对deadline。
/// 原生实现已通过本地回环；接口调用本身不是正式App/TUN或公网验收证明。
abstract interface class ProbeExchange {
  Future<ProbeResponse> get response;
  Future<void> close();
}

class _Round {
  final abort = Completer<void>();
  final drained = Completer<void>();
  ProbeExchange? exchange;
  Future<void>? closing;
  Future<ProbeOutcome>? decoding;
  bool cancelled = false;
  void cancel() {
    cancelled = true;
    stopWaiting();
  }

  void stopWaiting() {
    if (!abort.isCompleted) {
      abort.complete();
    }
  }
}

/// 默认无transport/origin；正式Monitor不注入传输。配置断言不能替代exchange路径。
class ProbeAdapter {
  ProbeAdapter({
    required int Function() clockMilliseconds,
    required ConnectionProbePolicy? policy,
    String? origin,
    ProbeEgressBaseline? baseline,
    ProbeExchange Function(ProbeRequest)? open,
  }) : _clock = clockMilliseconds,
       _policy = policy,
       _origin = origin,
       _baseline = baseline,
       _open = open,
       _truth = ConnectionTruth(
         clockMilliseconds: clockMilliseconds,
         policy:
             policy != null &&
                 origin != null &&
                 baseline != null &&
                 open != null &&
                 baseline.version == policy.egressBaselineVersion &&
                 policy.requiredFamilies.every(baseline.hasFamily)
             ? policy
             : null,
       ) {
    if (origin != null) {
      ProbeRequest.endpoint(origin);
    }
  }
  final int Function() _clock;
  final ConnectionProbePolicy? _policy;
  final String? _origin;
  final ProbeEgressBaseline? _baseline;
  final ProbeExchange Function(ProbeRequest)? _open;
  final ConnectionTruth _truth;
  _Round? _active;
  bool _disposed = false, _closeFailed = false;

  ConnectionSnapshot get snapshot {
    final value = _truth.snapshot;
    if (value.phase != ConnectionPhase.verifying) {
      _active?.cancel();
    }
    return value;
  }

  ConnectionSession start(ConnectionContext context) {
    if (_disposed) {
      throw StateError('probe_adapter_disposed');
    }
    final session = _truth.start(context);
    _active?.cancel();
    return session;
  }

  ConnectionSession invalidate(ConnectionContext context) {
    final session = _truth.invalidate(context);
    _active?.cancel();
    return session;
  }

  void disconnect() {
    _truth.disconnect();
    _active?.cancel();
  }

  bool engineRunning(ConnectionSession session) =>
      !_disposed && _truth.engineRunning(session);
  bool tunnelConfirmed(ConnectionSession session) =>
      !_disposed && _truth.tunnelConfirmed(session);
  bool tunnelUnconfirmed(ConnectionSession session) {
    if (_disposed) return false;
    final accepted = _truth.tunnelUnconfirmed(session);
    if (accepted) _active?.cancel();
    return accepted;
  }

  bool engineFailed(ConnectionSession session) {
    final accepted = _truth.engineFailed(session);
    if (accepted) {
      _active?.cancel();
    }
    return accepted;
  }

  Future<void> dispose() {
    _disposed = true;
    disconnect();
    return _active?.drained.future ?? Future<void>.value();
  }

  ProbeEvidence _unknown() => ProbeEvidence(
    policyVersion: _policy!.version,
    egressBaselineVersion: _policy.egressBaselineVersion,
    path: ProbeCheck.unknown,
  );

  Future<void> verify(
    ConnectionSession session, {
    bool configurationConfirmed = false,
  }) async {
    if (_disposed || _closeFailed || _active != null) {
      return;
    }
    final startedAt = _clock();
    final ticket = _truth.beginProbe(session);
    if (ticket == null) {
      return;
    }
    if (!configurationConfirmed) {
      _truth.completeProbe(ticket, _unknown());
      return;
    }
    final round = _Round();
    _active = round;
    final deadline = min(
      startedAt + _policy!.probeTimeoutMs,
      _policy.egressValidUntilMs,
    );
    final timer = Timer(
      Duration(milliseconds: deadline - _clock()),
      round.stopWaiting,
    );
    ProbeEvidence? result;
    try {
      result = await Future.any<ProbeEvidence?>([
        _collect(round, deadline, ticket),
        round.abort.future.then((_) => null),
      ]);
    } catch (_) {
      // 固定失败，不传播transport中的目标、IP或原始异常。
    } finally {
      round.stopWaiting(); // 先结束协议自有缓冲通道，再等唯一I/O资源所有者收口。
      await _close(round);
      final decoding = round.decoding;
      if (decoding != null) {
        await decoding;
      }
      timer.cancel();
      if (!round.cancelled) {
        _truth.completeProbe(
          ticket,
          !_closeFailed && result != null && _clock() < deadline
              ? result
              : _unknown(),
        );
      }
      if (identical(_active, round)) {
        _active = null;
      }
      round.drained.complete();
    }
  }

  Future<void> _close(_Round round) async {
    final exchange = round.exchange;
    if (exchange == null) {
      return;
    }
    try {
      // Future.sync同时捕获同步抛错；未完成前不可开始下轮/下一地址族。
      round.closing ??= Future<void>.sync(exchange.close);
      await round.closing;
    } catch (_) {
      _closeFailed = true;
    }
  }

  Future<ProbeEvidence?> _collect(
    _Round round,
    int deadline,
    ProbeTicket ticket,
  ) async {
    var path = ProbeCheck.unknown,
        dns = ProbeCheck.passed,
        tls = ProbeCheck.passed,
        payload = ProbeCheck.passed,
        nonce = ProbeCheck.passed,
        egress = ProbeCheck.passed;
    final families = <IpFamily, ProbeCheck>{};
    for (final family in _policy!.requiredFamilies) {
      if (round.cancelled ||
          round.abort.isCompleted ||
          _clock() >= deadline ||
          snapshot.phase != ConnectionPhase.verifying) {
        return null;
      }
      final request = ProbeRequest(
        ticket: ticket,
        origin: _origin!,
        nonce: ProbeRequest.newNonce(),
        family: family,
        deadlineMs: deadline,
        dnsDeadlineMs: min(deadline, _clock() + 3000),
      );
      round.exchange = _open!(request);
      round.closing = null;
      final response = await round.exchange!.response;
      if (round.cancelled || round.abort.isCompleted) {
        response.body.cancel();
        return null;
      }
      path = response.pathVerified ? ProbeCheck.passed : ProbeCheck.unknown;
      dns = response.dnsVerified ? ProbeCheck.passed : ProbeCheck.failed;
      tls = response.tlsVerified ? ProbeCheck.passed : ProbeCheck.failed;
      if (dns != ProbeCheck.passed ||
          tls != ProbeCheck.passed ||
          path != ProbeCheck.passed) {
        response.body.cancel();
        break;
      }
      round.decoding = decodeProbeResponse(
        response,
        nonce: request.nonce,
        family: family,
        baseline: _baseline!,
        cancelled: round.abort.future,
      );
      final value = await round.decoding!;
      payload = value.payload;
      nonce = value.nonce;
      egress = value.egress;
      families[family] = value.family;
      await _close(round);
      if (round.cancelled || round.abort.isCompleted || _closeFailed) {
        return null;
      }
      if (payload != ProbeCheck.passed ||
          nonce != ProbeCheck.passed ||
          egress != ProbeCheck.passed ||
          value.family != ProbeCheck.passed) {
        break;
      }
      // close已完成，才能释放该exchange并开始下一族。
      round.exchange = null;
      round.closing = null;
    }
    return ProbeEvidence(
      policyVersion: _policy.version,
      egressBaselineVersion: _policy.egressBaselineVersion,
      dns: dns,
      tls: tls,
      payload: payload,
      nonce: nonce,
      egress: egress,
      path: path,
      families: families,
    );
  }
}
