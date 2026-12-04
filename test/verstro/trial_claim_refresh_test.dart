import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/verstro/api/account_entitlement_models.dart';
import 'package:fl_clash/verstro/api/api_exceptions.dart';
import 'package:fl_clash/verstro/subscription_gate_plan.dart';
import 'package:fl_clash/verstro/util/purchase_route.dart';
import 'package:fl_clash/verstro/widgets/trial_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'account_entitlements_test.dart' as fixtures;

AccountEntitlements entitlements({
  required String status,
  List<Map<String, dynamic>> current = const [],
  List<Map<String, dynamic>> pending = const [],
}) => AccountEntitlements.fromJson({
  ...fixtures.snapshot(history: [], cursor: null),
  'current_service': {
    'status': status,
    'plan_id': status == 'none' ? '' : 'trial',
    'squad_tier': status == 'none' ? '' : 'standard',
    'remaining_bytes': 0,
    'max_devices': status == 'none' ? 0 : 1,
    'manual_node_selection': false,
  },
  'current': current,
  'pending': pending,
});

Map<String, dynamic> trialPendingGrant() => {
  'grant_id': 9,
  'source_kind': 'trial',
  'plan_id': 'trial',
  'plan_name': '试用',
  'squad_tier': 'standard',
  'status': 'activation_pending',
  'starts_at': '2026-09-22T00:00:00Z',
  'active_until': '2026-09-25T00:00:00Z',
  'remaining_service_seconds': 259200,
  'quota_bytes': 10737418240,
  'consumed_bytes': 0,
  'remaining_bytes': 10737418240,
  'is_estimated': true,
};

void main() {
  setUpAll(() async => loadAppLocalizations(const Locale('en')));

  group('trialProvisioningInProgress', () {
    test('pending_sync 视为开通中', () {
      expect(
        trialProvisioningInProgress(entitlements(status: 'pending_sync')),
        isTrue,
      );
    });

    test('待生效列表含试用视为开通中', () {
      expect(
        trialProvisioningInProgress(
          entitlements(status: 'none', pending: [trialPendingGrant()]),
        ),
        isTrue,
      );
    });

    test('纯 none 空态不是开通中', () {
      expect(trialProvisioningInProgress(entitlements(status: 'none')), isFalse);
    });

    test('已生效或已过期的试用不是开通中', () {
      // 后端会把生效中的试用放进 current（sourceKind=trial, status=active），
      // 不能据此永久显示「试用正在开通」。
      expect(
        trialProvisioningInProgress(
          entitlements(
            status: 'active',
            current: [
              {...trialPendingGrant(), 'status': 'active', 'is_estimated': false},
            ],
          ),
        ),
        isFalse,
      );
      expect(
        trialProvisioningInProgress(
          entitlements(status: 'expired', current: [
            {...trialPendingGrant(), 'status': 'expired', 'is_estimated': false},
          ]),
        ),
        isFalse,
      );
    });
  });

  group('planPickerServiceBanner', () {
    test('试用开通中优先于付款空态', () {
      expect(
        planPickerServiceBanner(
          entitlements(status: 'none', pending: [trialPendingGrant()]),
        ),
        'trial_activating',
      );
      expect(planPickerServiceBanner(entitlements(status: 'none')), 'none');
    });
  });

  group('shouldRefreshAccountAfterTrialClaimFailure', () {
    test('已领取与开通结果未知需刷新权益', () {
      expect(
        shouldRefreshAccountAfterTrialClaimFailure(
          const ConflictException('trial_claimed', 'already claimed'),
        ),
        isTrue,
      );
      expect(
        shouldRefreshAccountAfterTrialClaimFailure(
          const ServerException('开通结果待确认', 500),
        ),
        isTrue,
      );
    });

    test('未验证邮箱与未开放试用不刷权益卡', () {
      expect(
        shouldRefreshAccountAfterTrialClaimFailure(
          const BadRequestException('email_unverified', 'verify first'),
        ),
        isFalse,
      );
      expect(
        shouldRefreshAccountAfterTrialClaimFailure(
          const ForbiddenException('trial_disabled', 'closed'),
        ),
        isFalse,
      );
      expect(
        shouldRefreshAccountAfterTrialClaimFailure(
          const NetworkException('offline'),
        ),
        isFalse,
      );
    });
  });

  test('试用尚未生效时门禁继续停在套餐页', () {
    expect(
      planSubscriptionGate(
        hasData: true,
        hasError: false,
        isLoading: false,
        hasSubscription: false,
        isExpired: false,
      ),
      SubscriptionGateView.planPicker,
    );
    expect(
      planSubscriptionGate(
        hasData: true,
        hasError: false,
        isLoading: false,
        hasSubscription: true,
        isExpired: true,
      ),
      SubscriptionGateView.planPicker,
    );
  });
}
