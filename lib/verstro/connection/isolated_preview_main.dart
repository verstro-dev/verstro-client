import 'package:flutter/material.dart';

import 'connection_status_card.dart';
import 'connection_truth.dart';
import 'first_connection_client.dart';

// 独立预览只构造内存快照，不初始化账户、配置、核心或网络。
ConnectionSnapshot _previewSnapshot() {
  final truth = ConnectionTruth(clockMilliseconds: () => 1000);
  const context = ConnectionContext(
    configurationRevision: 1,
    networkEpoch: 1,
    accountEpoch: 1,
  );
  final session = truth.start(context);
  truth.engineRunning(session);
  truth.tunnelConfirmed(session);
  truth.beginProbe(session); // 无探针配置，不能升级为网络可用或服务端首连。
  return truth.snapshot;
}

class IsolatedConnectionPreview extends StatelessWidget {
  const IsolatedConnectionPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Verstro 隔离预览',
      home: Scaffold(
        appBar: AppBar(title: const Text('Verstro 隔离预览')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('模拟隧道状态；不读取现有客户端数据，不启动核心，也不验证真实首连。'),
              const SizedBox(height: 12),
              Builder(
                builder: (pageContext) => ConnectionStatusCard(
                  snapshot: _previewSnapshot(),
                  foreground: true,
                  locale: const Locale('zh', 'CN'),
                  firstConnection: const FirstConnectionView.unverified(),
                  onRetry: () {
                    ScaffoldMessenger.of(pageContext).showSnackBar(
                      const SnackBar(content: Text('隔离预览不会执行连接检查')),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void main() => runApp(const IsolatedConnectionPreview());
