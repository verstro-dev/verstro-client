import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

class _ProxyTransport extends CoreHandlerInterface {
  _ProxyTransport(this.reply);

  final Object? reply;

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    expect(method, CoreMethod.proxySelect);
    expect(arguments, {'group-name': 'route', 'proxy-name': 'us'});
    return reply;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _change = ChangeProxyParams(groupName: 'route', proxyName: 'us');

void main() {
  for (final incomplete in <Object?>[
    null,
    {},
    {'message': ''},
    {'changed': true},
  ]) {
    test(
      'a missing or incomplete native selection receipt fails: $incomplete',
      () async {
        await expectLater(
          _ProxyTransport(incomplete).changeProxy(_change),
          throwsA(isA<CoreMethodException>()),
        );
      },
    );
  }

  test('the receipt supplies the Core rejection message', () async {
    final reply = await _ProxyTransport({
      'message': 'Group is not selectable',
      'changed': false,
    }).changeProxy(_change);
    expect(reply, const ChangeProxyResult(message: 'Group is not selectable'));
  });

  for (final changed in [true, false]) {
    test(
      'the receipt says if the native selection changed: $changed',
      () async {
        final reply = await _ProxyTransport({
          'message': '',
          'changed': changed,
        }).changeProxy(_change);
        expect(reply, ChangeProxyResult(changed: changed));
      },
    );
  }

  test('the verified primary selector outranks an unapplied preference', () {
    const group = Group(
      name: 'route',
      type: GroupType.Selector,
      now: 'sg',
      nativeSelection: {
        'schema': 'verstro.native-selection/v1',
        'serial': 1,
        'ready': true,
        'mode': 'global',
        'global': 'route',
        'primary': 'route',
        'selected': 'sg',
        'concreteLeaf': true,
      },
    );
    expect(group.getCurrentSelectedName('us'), 'sg');
  });

  test('without a verified read, the saved preference is retained', () {
    const group = Group(name: 'route', type: GroupType.Selector, now: 'sg');
    expect(group.getCurrentSelectedName('us'), 'us');
  });
}
