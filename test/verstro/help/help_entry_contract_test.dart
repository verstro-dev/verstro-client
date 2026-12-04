import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('工具页打开原生帮助中心与 Verstro 关于页', () {
    final tools = File('lib/views/tools.dart').readAsStringSync();
    expect(tools, contains('context.appLocalizations.vHelpTitle'));
    expect(tools, contains('child: VerstroHelpCenterPage()'));
    expect(tools, contains('widget: const AboutView()'));
  });

  test('托管配置由会话维护，退出账号时本地配置仍可用', () {
    final application = File('lib/main.dart').readAsStringSync();
    expect(application, contains('child: const Application()'));
    final managed = File(
      'lib/verstro/managed_profiles.dart',
    ).readAsStringSync();
    expect(managed, contains('ref.onDispose(managed._session.invalidate)'));
    final logout = managed.substring(managed.indexOf('Future<void> logout()'));
    expect(
      logout,
      contains('if (managed.contains(_ref.read(currentProfileIdProvider)))'),
    );
    expect(logout, contains('await setup.setRunning(false)'));
    expect(logout, contains('for (final id in managed)'));
  });

  test('Bootstrap 保留启动自动连接迁移和 BootGuard', () {
    final source = File('lib/bootstrap.dart').readAsStringSync();
    expect(source, contains('kVerstroAutoRunOffV1'));
    expect(source, contains('planAutoRunOffOnce('));
    expect(source, contains('bootGuard.evaluate('));
  });

  test('Application 初始化完成后打开新手引导，再检查 Verstro 更新', () {
    final source = File('lib/application.dart').readAsStringSync();
    final startup = source.indexOf('await bootstrap.attach();');
    final launch = source.indexOf('await maybeLaunchVerstroOnboarding(');
    expect(startup, greaterThanOrEqualTo(0));
    expect(launch, greaterThan(startup));
    final setting = source.indexOf('.autoCheckUpdate', launch);
    final update = source.indexOf('unawaited(runUpdateCheck(', launch);
    expect(setting, greaterThan(launch));
    expect(update, greaterThan(setting));
  });

  test('所有 App 可操作 Telegram 支持入口都使用 verstro_chat', () {
    final sources = [
      File('lib/verstro/pages/usdt_invoice_page.dart').readAsStringSync(),
      File('lib/verstro/help/help_center_page.dart').readAsStringSync(),
      File('lib/views/about.dart').readAsStringSync(),
    ].join('\n');

    expect(sources, isNot(contains('https://t.me/VerstroSupportBot')));
    expect(RegExp(r'https://t\.me/verstro_chat').allMatches(sources).length, 3);
  });

  test('关于页联系区把公开群和私下邮箱警示分别放在对应可操作入口之后', () {
    final source = File('lib/views/about.dart').readAsStringSync();
    final contactStart = source.indexOf(
      'title: appLocalizations.vAboutContactSection',
    );
    final contactEnd = source.indexOf(
      'title: appLocalizations.vAboutWebsiteSection',
      contactStart + 1,
    );
    expect(contactStart, greaterThanOrEqualTo(0));
    expect(contactEnd, greaterThan(contactStart));

    final contact = source.substring(contactStart, contactEnd);
    final group = contact.indexOf("url: 'https://t.me/verstro_chat'");
    final groupWarning = contact.indexOf('vSupportPublicGroupPrivacy');
    final email = contact.indexOf("url: 'mailto:feedback@verstro.com'");
    final emailWarning = contact.indexOf('vSupportFeedbackPrivacy');

    expect(group, greaterThanOrEqualTo(0));
    expect(groupWarning, greaterThan(group));
    expect(email, greaterThan(groupWarning));
    expect(emailWarning, greaterThan(email));
  });

  test('四语公开群警示覆盖全部禁发项与允许诊断项', () {
    final required = <String, List<String>>{
      'zh': [
        '邮箱',
        '订单号',
        'TXID',
        '钱包截图',
        '卡码',
        '订阅链接',
        '密码',
        '验证码',
        '私钥',
        '助记词',
        '平台',
        '版本',
        '错误文字',
        '发生时间',
      ],
      'en': [
        'email',
        'order number',
        'TXID',
        'wallet screenshot',
        'card code',
        'subscription link',
        'password',
        'verification code',
        'private key',
        'recovery phrase',
        'platform',
        'version',
        'error text',
        'when it happened',
      ],
      'ja': [
        'メールアドレス',
        '注文番号',
        'TXID',
        'ウォレットのスクリーンショット',
        'カードコード',
        '購読リンク',
        'パスワード',
        '認証コード',
        '秘密鍵',
        'リカバリーフレーズ',
        'プラットフォーム',
        'バージョン',
        'エラー文',
        '発生時刻',
      ],
      'ru': [
        'адрес электронной почты',
        'номер заказа',
        'TXID',
        'снимки кошелька',
        'коды карт',
        'ссылки подписки',
        'пароли',
        'коды подтверждения',
        'приватные ключи',
        'сид-фразы',
        'платформу',
        'версию',
        'текст ошибки',
        'время возникновения',
      ],
    };

    for (final entry in required.entries) {
      final source = File('arb/intl_${entry.key}.arb').readAsStringSync();
      final arb = jsonDecode(source) as Map<String, dynamic>;
      final warning = arb['vSupportPublicGroupPrivacy'] as String?;
      expect(warning, isNotNull, reason: entry.key);
      if (warning == null) continue;
      for (final token in entry.value) {
        expect(warning, contains(token), reason: '${entry.key}: $token');
      }
      expect(source, isNot(contains('VerstroSupportBot')));
    }
  });

  test('四语 feedback 邮箱允许私下敏感信息但禁止核心凭据', () {
    final forbidden = <String, List<String>>{
      'zh': ['密码', '验证码', '私钥', '助记词'],
      'en': ['password', 'verification code', 'private key', 'recovery phrase'],
      'ja': ['パスワード', '認証コード', '秘密鍵', 'リカバリーフレーズ'],
      'ru': ['пароли', 'коды подтверждения', 'приватные ключи', 'сид-фразы'],
    };

    for (final entry in forbidden.entries) {
      final arb =
          jsonDecode(File('arb/intl_${entry.key}.arb').readAsStringSync())
              as Map<String, dynamic>;
      final warning = arb['vSupportFeedbackPrivacy'] as String?;
      expect(warning, isNotNull, reason: entry.key);
      if (warning == null) continue;
      expect(warning, contains('feedback@verstro.com'));
      for (final token in entry.value) {
        expect(warning, contains(token), reason: '${entry.key}: $token');
      }
    }
  });
}
