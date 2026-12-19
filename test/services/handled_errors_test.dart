import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/services/diagnostics/log_error.dart';
import 'package:rasikh/services/local_notifications.dart';

import '../helpers/memory_log.dart';

void main() {
  test('logError writes handled errors to the log', () async {
    final log = attachMemoryLog();
    logError('notifications.schedule', StateError('boom'), StackTrace.current);
    await Future<void>.delayed(Duration.zero);
    final entry = (await log.entries()).single;
    expect(entry.source, 'notifications.schedule');
    expect(entry.error, contains('boom'));
    expect(entry.stack, isNotNull);
  });

  test('guarded returns the fallback and logs a failure', () async {
    final log = attachMemoryLog();
    final value = await guarded(
      'test.fail',
      Future<int>.error(StateError('nope')),
      timeout: const Duration(seconds: 1),
      fallback: 7,
    );
    expect(value, 7);
    expect((await log.entries()).single.source, 'test.fail');
  });

  testWidgets('guarded returns the fallback and logs a timeout', (
    tester,
  ) async {
    final log = attachMemoryLog();
    int? value;
    unawaited(
      guarded(
        'test.hang',
        Completer<int>().future,
        timeout: const Duration(seconds: 5),
        fallback: 3,
      ).then((v) => value = v),
    );
    await tester.pump(const Duration(seconds: 4));
    expect(value, isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(value, 3);
    expect((await log.entries()).single.error, contains('CallTimeout'));
  });

  test('guarded passes answers through without logging', () async {
    final log = attachMemoryLog();
    final value = await guarded(
      'test.ok',
      Future.value(1),
      timeout: const Duration(seconds: 1),
      fallback: 0,
    );
    expect(value, 1);
    expect(await log.entries(), isEmpty);
  });

  group('awaitPermissionAnswer', () {
    testWidgets('uses the answer when it arrives', (tester) async {
      final answer = Completer<bool>();
      bool? result;
      unawaited(
        awaitPermissionAnswer(
          answer.future,
          check: () async => false,
        ).then((v) => result = v),
      );
      answer.complete(true);
      await tester.pump();
      expect(result, isTrue);
    });

    testWidgets('reads the state after resume when no answer comes', (
      tester,
    ) async {
      final log = attachMemoryLog();
      bool? result;
      unawaited(
        awaitPermissionAnswer(
          Completer<bool>().future,
          check: () async => true,
        ).then((v) => result = v),
      );
      // The system dialog pauses the app, then the user comes back.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(seconds: 5));
      expect(result, isNull);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(seconds: 1));
      expect(result, isNull);
      await tester.pump(const Duration(seconds: 1));
      expect(result, isTrue);
      expect((await log.entries()).single.source, 'notifications.permission');
    });

    testWidgets('reads the state when the request fails', (tester) async {
      attachMemoryLog();
      bool? result;
      unawaited(
        awaitPermissionAnswer(
          Future<bool>.error(StateError('in progress')),
          check: () async => false,
        ).then((v) => result = v),
      );
      await tester.pump();
      expect(result, isFalse);
    });

    testWidgets('gives up after the timeout', (tester) async {
      attachMemoryLog();
      bool? result;
      unawaited(
        awaitPermissionAnswer(
          Completer<bool>().future,
          check: () async => true,
          timeout: const Duration(seconds: 30),
        ).then((v) => result = v),
      );
      await tester.pump(const Duration(seconds: 30));
      expect(result, isTrue);
    });
  });
}
