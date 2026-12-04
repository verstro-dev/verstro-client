import 'package:fl_clash/verstro/pages/account_page.dart';
import 'package:fl_clash/verstro/verstro_gate.dart';
import 'package:flutter/widgets.dart';

class VerstroAccountEntry extends StatelessWidget {
  const VerstroAccountEntry({super.key});

  @override
  Widget build(BuildContext context) {
    return const VerstroGate(
      requireSubscription: false,
      embedded: true,
      child: VerstroAccountPage(),
    );
  }
}
