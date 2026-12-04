import 'package:flutter/material.dart';
import 'connection_truth.dart';
import 'first_connection_client.dart';

/// 状态仅代表最近一次本地观察。该组件没有网络/核心调用，重试由外层注入。
class ConnectionStatusCard extends StatelessWidget {
  const ConnectionStatusCard({
    super.key,
    required this.snapshot,
    required this.foreground,
    required this.locale,
    required this.onRetry,
    this.firstConnection = const FirstConnectionView.unverified(),
  });
  final ConnectionSnapshot snapshot;
  final bool foreground;
  final Locale locale;
  final VoidCallback onRetry;
  final FirstConnectionView firstConnection;
  @override
  Widget build(BuildContext context) {
    final zh = locale.languageCode == 'zh';
    final traditional =
        locale.scriptCode == 'Hant' ||
        ['TW', 'HK', 'MO'].contains(locale.countryCode);
    String text(String cn, String tw, String en) =>
        zh ? (traditional ? tw : cn) : en;
    final heading = text('连接状态', '連線狀態', 'Connection status');
    final idle = snapshot.phase == ConnectionPhase.disconnected;
    final detected =
        snapshot.phase == ConnectionPhase.tunnelStarted ||
        (snapshot.phase == ConnectionPhase.limited &&
            snapshot.reason == ConnectionReason.probeNotConfigured);
    final title = !foreground && !idle
        ? text('核验已暂停', '核驗已暫停', 'Checks paused')
        : switch (snapshot.phase) {
            ConnectionPhase.disconnected => text(
              '未在核验连接',
              '未在核驗連線',
              'Not checking a connection',
            ),
            ConnectionPhase.starting => text(
              '正在确认隧道',
              '正在確認隧道',
              'Confirming tunnel',
            ),
            ConnectionPhase.verifying => text(
              '正在验证指定路径',
              '正在驗證指定路徑',
              'Verifying selected path',
            ),
            ConnectionPhase.available => text(
              '指定路径最近验证通过',
              '指定路徑最近驗證通過',
              'Selected path recently verified',
            ),
            _ =>
              detected
                  ? text('已检测到隧道', '已偵測到隧道', 'Tunnel observed')
                  : text('隧道尚未确认', '隧道尚未確認', 'Tunnel not confirmed'),
          };
    final detail = idle
        ? text(
            '使用连接按钮启动；本卡片不会自动连接。',
            '使用連線按鈕啟動；本卡片不會自動連線。',
            'Use the connect button to start. This card never connects automatically.',
          )
        : !foreground
        ? text(
            '回到前台后重新检查，旧结果不再有效。',
            '回到前景後重新檢查，舊結果不再有效。',
            'Checks resume in the foreground. Previous evidence is invalid.',
          )
        : detected
        ? text(
            '网络尚未验证。探针服务未配置，此状态不代表互联网可用。',
            '網路尚未驗證。探針服務未設定，此狀態不代表網際網路可用。',
            'Network not verified. The probe service is not configured; this is not proof of internet access.',
          )
        : text(
            '只读检查本机核心；计时、IP地区或启动开关不能证明网络可用。',
            '唯讀檢查本機核心；計時、IP地區或啟動開關不能證明網路可用。',
            'Read-only core check. Uptime, IP location, and the start switch do not prove network access.',
          );
    return Semantics(
      container: true,
      label: heading,
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(heading, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(detail),
              const SizedBox(height: 8),
              Text(
                firstConnection.recorded
                    ? text(
                        '服务端已记录这个账户的首连',
                        '服務端已記錄這個帳戶的首連',
                        'The server has recorded this account’s first connection',
                      )
                    : text(
                        '尚未验证首连',
                        '尚未驗證首連',
                        'First connection is not verified yet',
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: idle || !foreground ? null : onRetry,
                child: Text(text('重新检查状态', '重新檢查狀態', 'Recheck status')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
