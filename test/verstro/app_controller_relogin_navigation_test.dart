import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('navigation targets the owning provider container', () {
    final first = ProviderContainer.test();
    final second = ProviderContainer.test();
    first.read(currentPageLabelProvider.notifier).value = PageLabel.account;
    second.read(currentPageLabelProvider.notifier).value = PageLabel.proxies;
    expect(first.read(currentPageLabelProvider), PageLabel.account);
    expect(second.read(currentPageLabelProvider), PageLabel.proxies);
  });
}
