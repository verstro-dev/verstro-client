// 三态「免费试用」卡 (C4, surface M4 试用). 挂 plan_picker(无订阅).
//   !enabled || claimed → 不显(到期回流者不见失败 CTA)
//   未验证邮箱 → 「验证邮箱后可领」+ 重发验证邮件
//   可领取 → 「N 天·XGB + 立即领取」, 领取成功刷新账户权益并短轮询订阅，
//   门控在订阅有效后自动进首页

import 'dart:async';

import 'package:fl_clash/common/common.dart' show appLocalizations;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_exceptions.dart';
import '../api/api_models.dart';
import '../providers/account_refresh.dart';
import '../providers/auth_provider.dart';
import '../providers/backend_api_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/trial_provider.dart';
import 'email_verify_form.dart';

/// 领取失败时是否仍可能已占位（已领取 / 开通结果未知），需刷新权益卡。
/// 500 的业务码会被收成 `server_error`，仍按结果待确认刷新。
@visibleForTesting
bool shouldRefreshAccountAfterTrialClaimFailure(BackendException error) {
  if (error is NetworkException) return false;
  return switch (error.code) {
    'trial_claimed' || 'provision_failed' || 'server_error' => true,
    _ => false,
  };
}

class TrialCard extends ConsumerStatefulWidget {
  const TrialCard({
    super.key,
    this.pollInterval = const Duration(seconds: 2),
    this.pollAttempts = 15,
  });

  final Duration pollInterval;
  final int pollAttempts;

  @override
  ConsumerState<TrialCard> createState() => _TrialCardState();
}

class _TrialCardState extends ConsumerState<TrialCard> {
  bool _busy = false;
  int _pollGeneration = 0;

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
    );
  }

  Future<void> _refreshAccountAndTrial() async {
    invalidateAccount(ref.invalidate);
    ref.invalidate(trialStatusProvider);
  }

  Future<SubscriptionDto?> _readSubscription() async {
    try {
      return await ref.read(subscriptionProvider.future);
    } catch (_) {
      return null;
    }
  }

  bool _subscriptionReady(SubscriptionDto? sub) =>
      sub != null && sub.hasSubscription && !sub.isExpired;

  /// 短轮询直到订阅有效或超时。门禁自行切首页，此处不放宽门禁。
  Future<void> _pollUntilSubscriptionActive() async {
    final generation = ++_pollGeneration;
    for (var attempt = 0; attempt < widget.pollAttempts; attempt++) {
      await Future<void>.delayed(widget.pollInterval);
      if (!mounted || generation != _pollGeneration) return;
      await _refreshAccountAndTrial();
      if (!mounted || generation != _pollGeneration) return;
      if (_subscriptionReady(await _readSubscription())) return;
    }
  }

  Future<void> _refreshThenPollIfNeeded() async {
    await _refreshAccountAndTrial();
    if (!mounted) return;
    if (_subscriptionReady(await _readSubscription())) return;
    if (!mounted) return;
    unawaited(_pollUntilSubscriptionActive());
  }

  Future<void> _claim() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final api = await ref.read(backendApiProvider.future);
      await api.claimTrial();
      if (!mounted) return;
      _toast(appLocalizations.vTrialActivated);
      await _refreshThenPollIfNeeded();
    } on BackendException catch (e) {
      if (shouldRefreshAccountAfterTrialClaimFailure(e)) {
        await _refreshThenPollIfNeeded();
      } else {
        ref.invalidate(trialStatusProvider);
      }
      if (mounted) _toast(e.message);
    } catch (e) {
      _toast(appLocalizations.vTrialClaimFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _pollGeneration++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tsAsync = ref.watch(trialStatusProvider);
    final user = ref.watch(authNotifierProvider).value?.user;
    final emailVerified = user?.isEmailVerified ?? false;
    final email = user?.email ?? '';
    return tsAsync.maybeWhen(
      data: (ts) {
        if (!ts.enabled || ts.claimed) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        final title = Row(
          children: [
            Icon(
              emailVerified
                  ? Icons.card_giftcard
                  : Icons.mark_email_unread_outlined,
              color: scheme.primary,
            ),
            const SizedBox(width: 8),
            Text(
              appLocalizations.vTrialTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        );
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            color: scheme.primaryContainer.withValues(alpha: 0.4),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: emailVerified
                    ? [
                        title,
                        const SizedBox(height: 4),
                        Text(
                          appLocalizations.vTrialSpec(ts.days, ts.trafficGb),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _busy ? null : _claim,
                            child: _busy
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(appLocalizations.vTrialClaimNow),
                          ),
                        ),
                      ]
                    : [
                        title,
                        const SizedBox(height: 4),
                        Text(
                          appLocalizations.vTrialVerifyEmailHint(ts.days),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        // 内联验证码表单 (plan 1-2): 无订阅用户只看到本卡, 必须能在此输码验证
                        VerstroEmailVerifyForm(email: email),
                      ],
              ),
            ),
          ),
        );
      },
      orElse: () => const SizedBox.shrink(), // loading / error / 未登录 → 不显示
    );
  }
}
