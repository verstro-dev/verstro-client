import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const previous = Profile(
    id: 17,
    url: 'https://test.invalid/old',
    autoUpdateDuration: Duration(days: 1),
    scriptId: 7,
    selectedMap: {'GLOBAL': 'Fixture'},
    exitTargets: {'GLOBAL': 'Fixture'},
  );

  test('rotating the same account source preserves its script and selectors', () {
    final target = previous.forSubscriptionUrl(
      'https://test.invalid/new',
      keepSettings: true,
    );
    expect(target.id, previous.id);
    expect(target.url, 'https://test.invalid/new');
    expect(target.scriptId, previous.scriptId);
    expect(target.selectedMap, previous.selectedMap);
    expect(target.exitTargets, previous.exitTargets);
    expect(target.overrides, previous.overrides);
  });

  test('another account starts with fresh profile settings', () {
    final target = previous.forSubscriptionUrl('https://test.invalid/new');
    expect(target.id, isNot(previous.id));
    expect(target.scriptId, isNull);
    expect(target.selectedMap, isEmpty);
    expect(target.exitTargets, isEmpty);
  });
}
