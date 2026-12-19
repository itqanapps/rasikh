import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rasikh/app/clock.dart';
import 'package:rasikh/data/providers.dart';
import 'package:rasikh/data/settings.dart';
import 'package:rasikh/data/settings_repository.dart';
import 'package:rasikh/services/updates/update_controller.dart';
import 'package:rasikh/services/updates/update_source.dart';

import '../data/test_db.dart';
import '../helpers/fake_update_source.dart';
import '../helpers/memory_log.dart';

void main() {
  final now = DateTime.utc(2026, 12, 19, 10);
  final ready = const AppSettings().copyWith(SettingKeys.onboardingDone, true);

  group('autoCheckDue', () {
    test('after setup, once a day', () {
      expect(autoCheckDue(ready, now), isTrue);
      final checked = ready.copyWith(
        SettingKeys.updateLastCheck,
        now.subtract(const Duration(hours: 23)),
      );
      expect(autoCheckDue(checked, now), isFalse);
      expect(autoCheckDue(checked, now.add(const Duration(hours: 1))), isTrue);
    });

    test('not during setup or with prompts off', () {
      expect(autoCheckDue(const AppSettings(), now), isFalse);
      expect(
        autoCheckDue(ready.copyWith(SettingKeys.updatePrompts, false), now),
        isFalse,
      );
    });

    test('a last check in the future (clock change) is ignored', () {
      final future = ready.copyWith(
        SettingKeys.updateLastCheck,
        now.add(const Duration(days: 5)),
      );
      expect(autoCheckDue(future, now), isTrue);
    });
  });

  group('shouldPrompt', () {
    test('respects skip and remind later', () {
      expect(shouldPrompt(ready, newRelease, now), isTrue);
      expect(
        shouldPrompt(
          ready.copyWith(SettingKeys.updateSkipped, newRelease.id),
          newRelease,
          now,
        ),
        isFalse,
      );
      expect(
        shouldPrompt(
          ready.copyWith(SettingKeys.updateSkipped, '0.1.9+2'),
          newRelease,
          now,
        ),
        isTrue,
      );
      final later = ready.copyWith(
        SettingKeys.updateRemindAfter,
        now.add(const Duration(days: 1)),
      );
      expect(shouldPrompt(later, newRelease, now), isFalse);
      expect(
        shouldPrompt(later, newRelease, now.add(const Duration(days: 1))),
        isTrue,
      );
      expect(
        shouldPrompt(
          ready.copyWith(SettingKeys.updatePrompts, false),
          newRelease,
          now,
        ),
        isFalse,
      );
    });
  });

  group('UpdateController', () {
    late ProviderContainer container;
    late FakeUpdateSource source;
    var clock = now;

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    Future<AppSettings> stored() =>
        SettingsRepository(container.read(databaseProvider)).load();

    setUp(() async {
      clock = now;
      source = FakeUpdateSource(available);
      final db = memoryDatabase();
      await SettingsRepository(db).set(SettingKeys.onboardingDone, true);
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(
            await SettingsRepository(db).load(),
          ),
          updateSourceProvider.overrideWithValue(source),
          clockProvider.overrideWithValue(() => clock),
        ],
      );
      addTearDown(container.dispose);
      container.listen(settingsProvider, (_, _) {});
    });

    UpdateController controller() => container.read(updateControllerProvider);

    test('the automatic check prompts once a day', () async {
      expect((await controller().autoCheck())?.id, '0.2.0+3');
      await settle();
      expect((await stored()).updateLastCheck, now);
      expect(await controller().autoCheck(), isNull);
      expect(source.checks, [false]);

      clock = now.add(const Duration(days: 1));
      expect(await controller().autoCheck(), isNotNull);
      expect(source.checks, [false, false]);
    });

    test('a failed check is retried at the next start', () async {
      source.result = const UpdateCheck(UpdateCheckStatus.failed);
      expect(await controller().autoCheck(), isNull);
      await settle();
      expect((await stored()).updateLastCheck, isNull);
      source.result = available;
      expect(await controller().autoCheck(), isNotNull);
    });

    test('remind me later waits three days', () async {
      await controller().remindLater();
      await settle();
      expect(
        (await stored()).updateRemindAfter,
        now.add(const Duration(days: 3)),
      );
      clock = now.add(const Duration(days: 2));
      expect(await controller().autoCheck(), isNull);
      clock = now.add(const Duration(days: 3));
      expect(await controller().autoCheck(), isNotNull);
    });

    test('skip this version, then show it again', () async {
      await controller().skip(newRelease);
      await settle();
      expect(await controller().autoCheck(), isNull);
      await controller().unskip();
      await settle();
      expect((await stored()).updateSkipped, isNull);
      clock = now.add(const Duration(days: 1));
      expect(await controller().autoCheck(), isNotNull);
    });

    test("don't ask again stops checks until turned back on", () async {
      await controller().remindLater();
      await controller().setPrompts(false);
      await settle();
      expect(await controller().autoCheck(), isNull);
      expect(source.checks, isEmpty);

      await controller().setPrompts(true);
      await settle();
      final s = await stored();
      expect(s.updatePrompts, isTrue);
      expect(s.updateRemindAfter, isNull);
      expect(await controller().autoCheck(), isNotNull);
    });

    test('a manual check is interactive and ignores the daily limit', () async {
      await controller().autoCheck();
      await settle();
      final result = await controller().checkNow();
      expect(result.status, UpdateCheckStatus.available);
      expect(source.checks, [false, true]);
    });

    test('without an update source nothing is checked', () async {
      final c = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(memoryDatabase())],
      );
      addTearDown(c.dispose);
      expect(await c.read(updateControllerProvider).autoCheck(), isNull);
    });
  });

  group('ChannelUpdateSource.parseCheck', () {
    test('reads an available release', () {
      final check = ChannelUpdateSource.parseCheck({
        'status': 'available',
        'version': '0.2.0',
        'build': 3,
        'notes': '  Faster map \n',
      });
      expect(check.status, UpdateCheckStatus.available);
      expect(check.info!.id, '0.2.0+3');
      expect(check.info!.notes, 'Faster map');
    });

    test('reads other answers and rejects bad ones', () {
      expect(
        ChannelUpdateSource.parseCheck({'status': 'upToDate'}).status,
        UpdateCheckStatus.upToDate,
      );
      expect(
        ChannelUpdateSource.parseCheck({'status': 'signInRequired'}).status,
        UpdateCheckStatus.signInRequired,
      );
      expect(
        ChannelUpdateSource.parseCheck(null).status,
        UpdateCheckStatus.failed,
      );
      expect(
        ChannelUpdateSource.parseCheck({'status': 'available'}).status,
        UpdateCheckStatus.failed,
      );
      final noNotes = ChannelUpdateSource.parseCheck({
        'status': 'available',
        'version': '0.2.0',
        'notes': ' ',
      });
      expect(noNotes.info!.notes, isNull);
      expect(noNotes.info!.id, '0.2.0');
    });
  });

  group('update failures', () {
    test('platform codes map to calm categories', () {
      UpdateFailureKind kind(String? code) => UpdateFailure.fromCode(code).kind;
      for (final code in [
        'DOWNLOAD_FAILURE',
        'DOWNLOAD_FAILED',
        'NETWORK_FAILURE',
        'NEW_RELEASE_CHECK_FAILED',
      ]) {
        expect(kind(code), UpdateFailureKind.download, reason: code);
      }
      for (final code in ['INSTALLATION_FAILURE', 'INSTALL_FAILED']) {
        expect(kind(code), UpdateFailureKind.install, reason: code);
      }
      for (final code in [
        'INSTALLATION_CANCELED',
        'INSTALL_CANCELED',
        'UPDATE_CANCELED',
        'AUTHENTICATION_CANCELED',
        'HOST_ACTIVITY_INTERRUPTED',
      ]) {
        expect(kind(code), UpdateFailureKind.cancelled, reason: code);
      }
      expect(kind('AUTHENTICATION_FAILURE'), UpdateFailureKind.signIn);
      expect(kind('UPDATE_NOT_AVAILABLE'), UpdateFailureKind.notAvailable);
      expect(kind('NEW_RELEASE_NOT_AVAILABLE'), UpdateFailureKind.notAvailable);
      expect(kind('API_DISABLED'), UpdateFailureKind.other);
      expect(kind(null), UpdateFailureKind.other);
    });

    test('parseUpdate reads started and failed answers', () {
      expect(ChannelUpdateSource.parseUpdate({'status': 'started'}), isNull);
      final failure = ChannelUpdateSource.parseUpdate({
        'status': 'failed',
        'code': 'INSTALLATION_FAILURE',
        'message': 'Installation failed',
      })!;
      expect(failure.kind, UpdateFailureKind.install);
      expect(
        '$failure',
        'UpdateFailure(INSTALLATION_FAILURE): Installation failed',
      );
      expect(
        ChannelUpdateSource.parseUpdate(null)!.kind,
        UpdateFailureKind.other,
      );
    });

    group('through the channel', () {
      TestWidgetsFlutterBinding.ensureInitialized();
      const channel = MethodChannel('rasikh/updates');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      tearDown(() => messenger.setMockMethodCallHandler(channel, null));

      test('a failed install is returned and logged', () async {
        final log = attachMemoryLog();
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'update');
          return {
            'status': 'failed',
            'code': 'INSTALL_FAILED',
            'message': null,
          };
        });
        final failure = await const ChannelUpdateSource().startUpdate();
        expect(failure!.kind, UpdateFailureKind.install);
        await pumpEventQueue();
        final entries = await log.entries();
        expect(entries.single.source, 'updates.install');
        expect(entries.single.error, 'UpdateFailure(INSTALL_FAILED)');
      });

      test('a started update logs nothing', () async {
        final log = attachMemoryLog();
        messenger.setMockMethodCallHandler(
          channel,
          (call) async => {'status': 'started'},
        );
        expect(await const ChannelUpdateSource().startUpdate(), isNull);
        await pumpEventQueue();
        expect(await log.entries(), isEmpty);
      });

      test('a failed check logs the reason', () async {
        final log = attachMemoryLog();
        messenger.setMockMethodCallHandler(
          channel,
          (call) async => {
            'status': 'failed',
            'code': 'NETWORK_FAILURE',
            'message': 'Failed to fetch releases',
          },
        );
        final check = await const ChannelUpdateSource().checkForUpdate();
        expect(check.status, UpdateCheckStatus.failed);
        await pumpEventQueue();
        final entries = await log.entries();
        expect(entries.single.source, 'updates.check');
        expect(
          entries.single.error,
          'UpdateFailure(NETWORK_FAILURE): Failed to fetch releases',
        );
      });
    });
  });

  test('settings round-trip the stored update state', () {
    final s = const AppSettings()
        .copyWith(SettingKeys.updateLastCheck, now)
        .copyWith(SettingKeys.updateSkipped, '0.2.0+3');
    expect(s.updateLastCheck, now);
    expect(s.updateSkipped, '0.2.0+3');
    expect(s.updatePrompts, isTrue);
    expect(s.updateRemindAfter, isNull);
  });
}
