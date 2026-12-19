import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/clock.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import 'update_source.dart';

/// Automatic checks happen at most this often.
const autoCheckInterval = Duration(days: 1);

/// «Remind me later» waits this long.
const remindLaterDelay = Duration(days: 3);

/// Whether a quiet check on app start is due: prompts are on, setup is
/// done and the last successful check is a day old (or in the future,
/// after a clock change).
bool autoCheckDue(AppSettings s, DateTime now) {
  if (!s.updatePrompts || !s.onboardingDone) return false;
  final last = s.updateLastCheck;
  return last == null ||
      last.isAfter(now) ||
      now.difference(last) >= autoCheckInterval;
}

/// Whether an automatic check that found [info] should prompt: prompts are
/// on, this version was not skipped and no «remind me later» is pending.
bool shouldPrompt(AppSettings s, UpdateInfo info, DateTime now) {
  if (!s.updatePrompts || s.updateSkipped == info.id) return false;
  final remindAfter = s.updateRemindAfter;
  return remindAfter == null || !now.isBefore(remindAfter);
}

/// Update checks and the user's answers to the update prompt, stored in
/// settings.
class UpdateController {
  UpdateController(this._ref);

  final Ref _ref;

  UpdateSource get _source => _ref.read(updateSourceProvider);
  DateTime _now() => _ref.read(clockProvider)();
  SettingsNotifier get _settings => _ref.read(settingsProvider.notifier);

  /// The quiet check on app start. Returns the version to prompt for, or
  /// null when there is nothing to show.
  Future<UpdateInfo?> autoCheck() async {
    if (!_source.isAvailable) return null;
    final now = _now();
    if (!autoCheckDue(_ref.read(settingsProvider), now)) return null;
    final result = await _source.checkForUpdate();
    await _recordCheck(result);
    final info = result.info;
    if (result.status != UpdateCheckStatus.available || info == null) {
      return null;
    }
    return shouldPrompt(_ref.read(settingsProvider), info, now) ? info : null;
  }

  /// A check the user asked for: may ask the tester to sign in, and its
  /// result is always shown (even for a skipped version).
  Future<UpdateCheck> checkNow() async {
    final result = await _source.checkForUpdate(interactive: true);
    await _recordCheck(result);
    return result;
  }

  Future<void> _recordCheck(UpdateCheck result) async {
    // Only answers count as a check, so a failed one is retried at the
    // next start.
    if (result.status == UpdateCheckStatus.available ||
        result.status == UpdateCheckStatus.upToDate) {
      await _settings.set(SettingKeys.updateLastCheck, _now());
    }
  }

  /// Starts the download and install. Returns null when it started, or why
  /// it failed.
  Future<UpdateFailure?> startUpdate() => _source.startUpdate();

  /// «Remind me later»: no prompt for [remindLaterDelay].
  Future<void> remindLater() => _settings.set(
    SettingKeys.updateRemindAfter,
    _now().add(remindLaterDelay),
  );

  /// «Skip this version»: no prompt for [info] again.
  Future<void> skip(UpdateInfo info) =>
      _settings.set(SettingKeys.updateSkipped, info.id);

  /// Prompts for the skipped version again.
  Future<void> unskip() => _settings.reset(SettingKeys.updateSkipped);

  /// Turns update prompts on or off («don't ask again» turns them off).
  Future<void> setPrompts(bool enabled) async {
    await _settings.set(SettingKeys.updatePrompts, enabled);
    if (enabled) await _settings.reset(SettingKeys.updateRemindAfter);
  }
}

final updateControllerProvider = Provider(UpdateController.new);
