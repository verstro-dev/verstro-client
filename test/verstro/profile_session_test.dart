import 'dart:async';
import 'dart:io';

import 'package:fl_clash/verstro/profile_session.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

class _CopyThenInvalidate implements File {
  _CopyThenInvalidate(this.file, this.invalidate);
  final File file;
  final void Function() invalidate;
  @override
  Future<File> copy(String path) async {
    final copied = await file.copy(path);
    invalidate();
    return copied;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'a stale or failed staged copy cannot corrupt the working cache',
    () async {
      final dir = await Directory.systemTemp.createTemp('verstro-commit-');
      addTearDown(() => dir.delete(recursive: true));
      final source = File('${dir.path}/source');
      final target = File('${dir.path}/working');
      final staged = File('${dir.path}/staged');
      await source.writeAsString('new');
      await target.writeAsString('working');
      var current = true;
      await expectLater(
        commitProfileFile(
          _CopyThenInvalidate(source, () {
            current = false;
          }),
          target,
          staged,
          isCurrent: () => current,
        ),
        throwsA(isA<StaleProfileUpdate>()),
      );
      expect(await target.readAsString(), 'working');
      expect(await staged.exists(), false);
      await expectLater(
        commitProfileFile(File('${dir.path}/missing'), target, staged),
        throwsA(isA<FileSystemException>()),
      );
      expect(await target.readAsString(), 'working');
      await commitProfileFile(source, target, staged);
      expect(await target.readAsString(), 'new');
      expect(await staged.exists(), false);
      await staged.writeAsString('someone else');
      await expectLater(
        commitProfileFile(source, target, staged),
        throwsStateError,
      );
      expect(await staged.readAsString(), 'someone else');
    },
  );

  test(
    'binding stores no credential and rejects account/source changes or malformed records',
    () {
      final binding = ManagedProfileBinding(
        1,
        42,
        'https://test.invalid/token-a',
      );
      expect(binding.encode(), isNot(contains('token-a')));
      final restored = ManagedProfileBinding.decode(binding.encode())!;
      expect(restored.matches(1, 42, 'https://test.invalid/token-a'), true);
      expect(restored.matches(2, 42, 'https://test.invalid/token-a'), false);
      expect(restored.matches(1, 43, 'https://test.invalid/token-a'), false);
      expect(restored.matches(1, 42, 'https://test.invalid/token-b'), false);
      for (final raw in [
        null,
        '',
        '{}',
        '{"account":1,"profile":42,"source":"bad"}',
        '[]',
      ]) {
        expect(ManagedProfileBinding.decode(raw), isNull);
      }
    },
  );

  test(
    'different sources never overwrite the same cached file, even if B fails',
    () async {
      final dir = await Directory.systemTemp.createTemp('verstro-source-');
      addTearDown(() => dir.delete(recursive: true));
      final b = Profile(
        id: 42,
        url: 'https://test.invalid/b',
        autoUpdateDuration: Duration.zero,
        lastUpdateDate: DateTime.utc(2026),
      );
      final oldB = File('${dir.path}/${b.fileName}');
      await oldB.writeAsString('working B');
      final a = b.forSubscriptionUrl('https://test.invalid/a');
      expect(a.id, isNot(b.id));
      expect(a.lastUpdateDate, isNull);
      await File('${dir.path}/${a.fileName}').writeAsString('late A');
      // B has only its original cache after a failed refresh.
      expect(await oldB.readAsString(), 'working B');
      expect(b.forSubscriptionUrl(b.url, keepSettings: true), same(b));
    },
  );

  test(
    'invalidate cancels the old network wait so the next account proceeds',
    () async {
      final session = ProfileSession();
      final started = Completer<void>();
      final request = Completer<void>();
      final a = session.run(
        session.capture(() => true),
        (_) async {
          started.complete();
          await request.future;
        },
        cancel: () => request.completeError(const StaleProfileUpdate()),
      );
      final rejected = expectLater(a, throwsA(isA<StaleProfileUpdate>()));
      await started.future;
      session.invalidate();
      final b = session.run(session.capture(() => true), (_) async => 'B');
      await rejected;
      expect(await b, 'B');
    },
  );

  test(
    'permission-triggered restart can finish setup before outer queue entry',
    () async {
      final session = ProfileSession();
      final current = session.capture(() => true);
      final events = <String>[];
      await session.prepareAndRun(
        current,
        prepare: () async {
          await session.prepareAndRun(
            current,
            prepare: () async => true,
            action: (_) async {
              events.add('restart setup');
            },
          );
          // The real authorization-success path returns restart-handled.
          return false;
        },
        action: (_) async {
          events.add('duplicate outer setup');
        },
      );
      expect(events, ['restart setup']);
    },
  );

  test('B cannot use the retained A file when its download fails', () async {
    final dir = await Directory.systemTemp.createTemp('verstro-profile-');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/profile');
    await file.writeAsString('account A');
    final session = ProfileSession();
    final current = session.capture(() => true);
    await expectLater(
      session.run(current, (_) async => throw const HttpException('offline')),
      throwsA(isA<HttpException>()),
    );
    expect(await file.readAsString(), 'account A');
    expect(
      managedProfileReady(
        signedIn: true,
        subscriptionReady: true,
        subscriptionUrl: 'https://test.invalid/account-b',
        profileUrl: 'https://test.invalid/account-a',
        downloaded: true,
      ),
      false,
    );
  });

  test('late A download cannot commit or apply after B takes over', () async {
    final session = ProfileSession();
    final downloaded = Completer<void>();
    final events = <String>[];
    final aCurrent = session.capture(() => true);
    final a = session.run(aCurrent, (current) async {
      await downloaded.future;
      checkProfileSession(current);
      events.add('write A');
      events.add('apply A');
    });
    final aFailure = expectLater(a, throwsA(isA<StaleProfileUpdate>()));
    await Future<void>.delayed(Duration.zero);
    session.invalidate();
    final b = session.run(session.capture(() => true), (current) async {
      events.add('write B');
      checkProfileSession(current);
      events.add('apply B');
    });
    downloaded.complete();
    await aFailure;
    await b;
    expect(events, ['write B', 'apply B']);
  });

  test(
    'submitted old file copy finishes before B writes the same path',
    () async {
      final dir = await Directory.systemTemp.createTemp('verstro-profile-');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/profile');
      final session = ProfileSession();
      final writing = Completer<void>();
      final finishOldWrite = Completer<void>();
      var oldApplied = false;
      final a = session.run(session.capture(() => true), (current) async {
        writing.complete();
        await finishOldWrite.future;
        await file.writeAsString('A');
        checkProfileSession(current);
        oldApplied = true;
      });
      final aFailure = expectLater(a, throwsA(isA<StaleProfileUpdate>()));
      await writing.future;
      session.invalidate();
      final b = session.run(session.capture(() => true), (current) async {
        await file.writeAsString('B');
        checkProfileSession(current);
      });
      finishOldWrite.complete();
      await aFailure;
      await b;
      expect(await file.readAsString(), 'B');
      expect(oldApplied, false);
    },
  );

  test(
    'invalidated queued operation never starts and does not poison queue',
    () async {
      final session = ProfileSession();
      final stale = session.capture(() => true);
      session.invalidate();
      var called = false;
      await expectLater(
        session.run(stale, (_) async {
          called = true;
        }),
        throwsA(isA<StaleProfileUpdate>()),
      );
      expect(called, false);
      expect(await session.run(session.capture(() => true), (_) async => 7), 7);
    },
  );

  test(
    'same-account cached configuration remains eligible after network failure',
    () {
      expect(
        managedProfileReady(
          signedIn: true,
          subscriptionReady: true,
          subscriptionUrl: 'https://test.invalid/a',
          profileUrl: 'https://test.invalid/a',
          downloaded: true,
        ),
        true,
      );
      for (final state in [
        (
          signedIn: false,
          ready: true,
          url: 'https://test.invalid/a',
          downloaded: true,
        ),
        (
          signedIn: true,
          ready: false,
          url: 'https://test.invalid/a',
          downloaded: true,
        ),
        (signedIn: true, ready: true, url: '', downloaded: true),
        (
          signedIn: true,
          ready: true,
          url: 'https://test.invalid/a',
          downloaded: false,
        ),
      ]) {
        expect(
          managedProfileReady(
            signedIn: state.signedIn,
            subscriptionReady: state.ready,
            subscriptionUrl: state.url,
            profileUrl: state.url,
            downloaded: state.downloaded,
          ),
          false,
        );
      }
    },
  );
}
