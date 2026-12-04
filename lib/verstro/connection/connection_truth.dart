// 仅内存中的连接事实模型；不调用核心/网络，不产生服务端首连或商业资格。
enum ConnectionPhase {
  disconnected,
  starting,
  tunnelStarted,
  verifying,
  available,
  limited,
  failed,
}

enum ConnectionReason {
  none,
  tunnelUnconfirmed,
  probeNotConfigured,
  policyMismatch,
  egressBaselineExpired,
  dnsUnverified,
  tlsUnverified,
  responseUnverified,
  nonceUnverified,
  pathUnverified,
  egressUnverified,
  addressFamilyUnverified,
  evidenceExpired,
  probeTimeout,
  startTimeout,
  engineFailed,
  clockDiscontinuity,
}

enum ProbeCheck { unknown, passed, failed }

enum IpFamily { ipv4, ipv6 }

class ConnectionContext {
  const ConnectionContext({
    required this.configurationRevision,
    required this.networkEpoch,
    required this.accountEpoch,
  });

  final int configurationRevision, networkEpoch, accountEpoch;
}

/// 截止值属于当前注入时钟域；重建模型前须重新确认来源并重新换算，不能恢复旧policy。
class ConnectionProbePolicy {
  ConnectionProbePolicy({
    required this.version,
    required this.egressBaselineVersion,
    required this.egressValidUntilMs,
    required Set<IpFamily> requiredFamilies,
    this.probeTimeoutMs = 10000,
    this.evidenceTtlMs = 60000,
  }) : requiredFamilies = Set.unmodifiable(requiredFamilies) {
    if (version <= 0 ||
        egressBaselineVersion <= 0 ||
        egressValidUntilMs < 0 ||
        requiredFamilies.isEmpty ||
        probeTimeoutMs <= 0 ||
        evidenceTtlMs <= 0) {
      throw ArgumentError('invalid_connection_probe_policy');
    }
  }

  final int version, egressBaselineVersion, egressValidUntilMs;
  final int probeTimeoutMs, evidenceTtlMs;
  final Set<IpFamily> requiredFamilies;
}

class ProbeEvidence {
  ProbeEvidence({
    required this.policyVersion,
    required this.egressBaselineVersion,
    this.dns = ProbeCheck.unknown,
    this.tls = ProbeCheck.unknown,
    this.payload = ProbeCheck.unknown,
    this.nonce = ProbeCheck.unknown,
    this.path = ProbeCheck.unknown,
    this.egress = ProbeCheck.unknown,
    Map<IpFamily, ProbeCheck> families = const {},
  }) : families = Map.unmodifiable(families);

  final int policyVersion, egressBaselineVersion;
  final ProbeCheck dns, tls, payload, nonce, path, egress;
  final Map<IpFamily, ProbeCheck> families;
}

// 凭证只能由对应模型生成；使用对象身份而非时间戳比较，禁止跨实例复用。
class ConnectionSession {
  ConnectionSession._(this.generation, this.context);
  final int generation;
  final ConnectionContext context;
}

class ProbeTicket {
  ProbeTicket._(this.session, this.attempt);
  final ConnectionSession session;
  final int attempt;
}

class ConnectionSnapshot {
  const ConnectionSnapshot._(
    this.phase,
    this.reason,
    this.generation,
    this.evidenceExpiresAtMs,
    this.tunnelConfirmed,
  );
  final ConnectionPhase phase;
  final ConnectionReason reason;
  final int generation;
  final int? evidenceExpiresAtMs;

  /// 只表示本机核心报告隧道已建立。不是服务端首连，也不能代替探针。
  final bool tunnelConfirmed;

  // 本地模型没有能力声明服务端已认证，更不能据此解锁销售或奖励。
  bool get serverVerifiedFirstConnection => false;
}

class ConnectionTruth {
  ConnectionTruth({
    required int Function() clockMilliseconds,
    this.policy,
    this.startTimeoutMs = 30000,
  }) : _clock = clockMilliseconds {
    if (startTimeoutMs <= 0) throw ArgumentError('invalid_start_timeout');
  }

  final int Function() _clock;
  final ConnectionProbePolicy? policy;
  final int startTimeoutMs;
  int _generation = 0, _attempt = 0;
  int? _lastNow, _startDeadline, _probeDeadline, _evidenceExpiresAt;
  ConnectionContext? _context;
  ConnectionSession? _session;
  ProbeTicket? _ticket;
  bool _engine = false, _tun = false;
  // 绝对单调截止属于创建时钟域；连续性丢失后不可用start重置旧policy。
  bool _policyClockValid = true;
  ConnectionPhase _phase = ConnectionPhase.disconnected;
  ConnectionReason _reason = ConnectionReason.none;

  /// 调用方每次展示时读取，不应无限缓存此快照；无定时器也会立即反映过期。
  ConnectionSnapshot get snapshot {
    _readClock();
    return ConnectionSnapshot._(
      _phase,
      _reason,
      _generation,
      _evidenceExpiresAt,
      _tun,
    );
  }

  ConnectionSession start(ConnectionContext context) {
    final now = _readClock();
    final session = _newSession(context);
    _engine = false;
    _phase = ConnectionPhase.starting;
    _reason = ConnectionReason.none;
    _startDeadline = now + startTimeoutMs;
    return session;
  }

  /// 网络/配置失效后必须再次确认TUN；换账户额外丢弃核心状态。
  ConnectionSession invalidate(ConnectionContext context) {
    _readClock();
    final sameAccount = _context?.accountEpoch == context.accountEpoch;
    final retainStarting = sameAccount && _phase == ConnectionPhase.starting;
    final previousStartDeadline = _startDeadline;
    final retainEngine = _engine && sameAccount;
    final session = _newSession(context);
    _engine = retainEngine;
    if (retainStarting) {
      _phase = ConnectionPhase.starting;
      _reason = ConnectionReason.none;
      _startDeadline = previousStartDeadline;
      return session;
    }
    _phase = retainEngine
        ? ConnectionPhase.limited
        : ConnectionPhase.disconnected;
    _reason = retainEngine
        ? ConnectionReason.tunnelUnconfirmed
        : ConnectionReason.none;
    return session;
  }

  void disconnect() {
    _readClock();
    _generation++;
    _session = null;
    _clearEvidence();
    _startDeadline = null;
    _engine = false;
    _tun = false;
    _phase = ConnectionPhase.disconnected;
    _reason = ConnectionReason.none;
  }

  bool engineRunning(ConnectionSession session) {
    _readClock();
    if (!_accepts(session)) return false;
    _engine = true;
    if (_phase == ConnectionPhase.starting) {
      _startDeadline = null;
      _limited(ConnectionReason.tunnelUnconfirmed);
    }
    return true;
  }

  bool tunnelConfirmed(ConnectionSession session) {
    _readClock();
    if (!_accepts(session) || !_engine) return false;
    if (!_tun) {
      _tun = true;
      _phase = ConnectionPhase.tunnelStarted;
      _reason = ConnectionReason.none;
    }
    return true;
  }

  /// 来源刷新/失联先撤销TUN与全部路径证据，不停止已运行的核心。
  bool tunnelUnconfirmed(ConnectionSession session) {
    _readClock();
    if (!_accepts(session)) return false;
    _tun = false;
    _clearEvidence();
    if (_engine) _limited(ConnectionReason.tunnelUnconfirmed);
    return true;
  }

  bool engineFailed(ConnectionSession session) {
    _readClock();
    if (!_accepts(session)) return false;
    _fail(ConnectionReason.engineFailed);
    return true;
  }

  ProbeTicket? beginProbe(ConnectionSession session) {
    final now = _readClock();
    if (!_accepts(session) || !_engine || !_tun || _ticket != null) return null;
    if (!_policyClockValid) {
      _limited(ConnectionReason.clockDiscontinuity);
      return null;
    }
    final activePolicy = policy;
    if (activePolicy == null) {
      _limited(ConnectionReason.probeNotConfigured);
      return null;
    }
    if (now >= activePolicy.egressValidUntilMs) {
      _limited(ConnectionReason.egressBaselineExpired);
      return null;
    }
    final ticket = ProbeTicket._(session, ++_attempt);
    _ticket = ticket;
    _probeDeadline = now + activePolicy.probeTimeoutMs;
    _evidenceExpiresAt = null;
    _phase = ConnectionPhase.verifying;
    _reason = ConnectionReason.none;
    return ticket;
  }

  bool completeProbe(ProbeTicket ticket, ProbeEvidence evidence) {
    final now = _readClock();
    if (!identical(_ticket, ticket) || !_accepts(ticket.session)) return false;
    final activePolicy = policy!;
    final reason = _checkEvidence(evidence, activePolicy, now);
    _clearEvidence();
    if (reason != ConnectionReason.none) {
      _limited(reason);
      return true;
    }
    final ttlDeadline = now + activePolicy.evidenceTtlMs;
    _evidenceExpiresAt = ttlDeadline < activePolicy.egressValidUntilMs
        ? ttlDeadline
        : activePolicy.egressValidUntilMs;
    _phase = ConnectionPhase.available;
    _reason = ConnectionReason.none;
    return true;
  }

  bool _accepts(ConnectionSession session) =>
      identical(session, _session) &&
      _phase != ConnectionPhase.disconnected &&
      _phase != ConnectionPhase.failed;

  ConnectionSession _newSession(ConnectionContext context) {
    _clearEvidence();
    _startDeadline = null;
    _tun = false;
    _context = context;
    return _session = ConnectionSession._(++_generation, context);
  }

  void _clearEvidence() {
    _ticket = null;
    _probeDeadline = null;
    _evidenceExpiresAt = null;
  }

  void _limited(ConnectionReason reason) {
    _clearEvidence();
    _phase = ConnectionPhase.limited;
    _reason = reason;
  }

  void _fail(ConnectionReason reason) {
    _clearEvidence();
    _startDeadline = null;
    _engine = false;
    _tun = false;
    _phase = ConnectionPhase.failed;
    _reason = reason;
  }

  int _readClock() {
    final now = _clock();
    if (now < 0 || (_lastNow != null && now < _lastNow!)) {
      _policyClockValid = false;
      _generation++;
      _session = null;
      _tun = false;
      _startDeadline = null;
      if (_engine) {
        _limited(ConnectionReason.clockDiscontinuity);
      } else {
        _fail(ConnectionReason.clockDiscontinuity);
      }
    } else if (_phase == ConnectionPhase.starting && now >= _startDeadline!) {
      _fail(ConnectionReason.startTimeout);
    } else if (_phase == ConnectionPhase.verifying && now >= _probeDeadline!) {
      _limited(ConnectionReason.probeTimeout);
    } else if (_phase == ConnectionPhase.available) {
      if (now >= policy!.egressValidUntilMs) {
        _limited(ConnectionReason.egressBaselineExpired);
      } else if (now >= _evidenceExpiresAt!) {
        _limited(ConnectionReason.evidenceExpired);
      }
    }
    _lastNow = now;
    return now;
  }

  ConnectionReason _checkEvidence(
    ProbeEvidence evidence,
    ConnectionProbePolicy activePolicy,
    int now,
  ) {
    if (evidence.policyVersion != activePolicy.version ||
        evidence.egressBaselineVersion != activePolicy.egressBaselineVersion) {
      return ConnectionReason.policyMismatch;
    }
    if (now >= activePolicy.egressValidUntilMs) {
      return ConnectionReason.egressBaselineExpired;
    }
    if (evidence.path != ProbeCheck.passed) {
      return ConnectionReason.pathUnverified;
    }
    if (evidence.dns != ProbeCheck.passed) {
      return ConnectionReason.dnsUnverified;
    }
    if (evidence.tls != ProbeCheck.passed) {
      return ConnectionReason.tlsUnverified;
    }
    if (evidence.payload != ProbeCheck.passed) {
      return ConnectionReason.responseUnverified;
    }
    if (evidence.nonce != ProbeCheck.passed) {
      return ConnectionReason.nonceUnverified;
    }
    if (evidence.egress != ProbeCheck.passed) {
      return ConnectionReason.egressUnverified;
    }
    if (activePolicy.requiredFamilies.any(
      (family) => evidence.families[family] != ProbeCheck.passed,
    )) {
      return ConnectionReason.addressFamilyUnverified;
    }
    return ConnectionReason.none;
  }
}
