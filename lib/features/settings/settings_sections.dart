import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../services/notifications.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/list_card.dart';
import '../../shared/widgets/segmented_control.dart';
import 'settings_sheets.dart';

/// Stores a setting.
void _set<T>(WidgetRef ref, Setting<T> setting, T value) =>
    ref.read(settingsProvider.notifier).set(setting, value);

/// A compact segmented control at the end of a settings row.
Widget _segments<T>(
  double width,
  List<Segment<T>> segments,
  T selected,
  ValueChanged<T> onChanged,
) => SizedBox(
  width: width,
  child: SegmentedControl<T>(
    dense: true,
    segments: segments,
    selected: selected,
    onChanged: onChanged,
  ),
);

/// The name of an ISO weekday in the UI language.
String weekdayName(AppLocalizations l10n, int weekday) =>
    // 2024-01-01 was a Monday (ISO weekday 1).
    DateFormat('EEEE', l10n.localeName).format(DateTime(2024, 1, weekday));

/// Language, digits and theme.
class DisplaySettings extends ConsumerWidget {
  const DisplaySettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeading(l10n.settingsDisplay),
        ListCard(
          children: [
            ListRow(
              title: l10n.welcomeLanguage,
              value: s.language == AppLanguage.ar
                  ? l10n.languageArabic
                  : l10n.languageEnglish,
              onTap: () => showLanguageSheet(context),
            ),
            ListRow(
              title: l10n.settingsDigits,
              trailing: _segments(
                120,
                const [
                  Segment(DigitStyle.arabicIndic, '١٢٣'),
                  Segment(DigitStyle.western, '123'),
                ],
                s.digits,
                (v) => _set(ref, SettingKeys.digits, v),
              ),
            ),
            ListRow(
              title: l10n.settingsTheme,
              trailing: _segments(
                180,
                [
                  Segment(ThemeMode.system, l10n.themeSystem),
                  Segment(ThemeMode.light, l10n.themeLight),
                  Segment(ThemeMode.dark, l10n.themeDark),
                ],
                s.themeMode,
                (v) => _set(ref, SettingKeys.themeMode, v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Calendar, prominent calendar, Hijri adjustment and week start.
class DateSettings extends ConsumerWidget {
  const DateSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final offset = s.hijriOffset;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeading(l10n.settingsDate),
        ListCard(
          children: [
            ListRow(
              title: l10n.settingsCalendar,
              trailing: _segments(
                220,
                [
                  Segment(CalendarDisplay.hijri, l10n.calendarHijriName),
                  Segment(
                    CalendarDisplay.gregorian,
                    l10n.calendarGregorianName,
                  ),
                  Segment(CalendarDisplay.both, l10n.calendarBoth),
                ],
                s.calendarDisplay,
                (v) => _set(ref, SettingKeys.calendarDisplay, v),
              ),
            ),
            if (s.calendarDisplay == CalendarDisplay.both)
              ListRow(
                title: l10n.settingsPrimaryCalendar,
                subtitle: l10n.settingsPrimaryCalendarHint,
                trailing: _segments(
                  130,
                  [
                    Segment(CalendarSystem.hijri, l10n.calendarHijriDefinite),
                    Segment(
                      CalendarSystem.gregorian,
                      l10n.calendarGregorianDefinite,
                    ),
                  ],
                  s.primaryCalendar,
                  (v) => _set(ref, SettingKeys.primaryCalendar, v),
                ),
              ),
            ListRow(
              title: l10n.settingsHijriOffset,
              subtitle: l10n.settingsHijriOffsetHint,
              value: l10n.hijriOffsetValue(
                offset.abs(),
                applyDigitStyle(offset > 0 ? '+$offset' : '$offset', s.digits),
              ),
              onTap: () => showHijriOffsetSheet(context),
            ),
            ListRow(
              title: l10n.settingsWeekStart,
              value: weekdayName(l10n, s.weekStart),
              onTap: () => showWeekStartSheet(context),
            ),
          ],
        ),
      ],
    );
  }
}

/// Mushaf (read-only for now) and the estimated completion switch.
class MemorizationSettings extends ConsumerWidget {
  const MemorizationSettings({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeading(l10n.settingsMemorization),
        ListCard(
          children: [
            ListRow(
              title: l10n.settingsMushaf,
              subtitle: l10n.settingsMushafHint,
              value: l10n.mushafMadani(ref.number(604)),
            ),
            ListRow(
              title: l10n.statsEstimateTitle,
              subtitle: l10n.settingsEstimateHint,
              chevron: false,
              onTap: () => _set(
                ref,
                SettingKeys.estimatedCompletion,
                !s.estimatedCompletion,
              ),
              trailing: Switch(
                value: s.estimatedCompletion,
                onChanged: (v) => _set(ref, SettingKeys.estimatedCompletion, v),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The daily reminder: on/off and time. Turning it on asks the system for
/// permission; if that is denied it stays off.
class ReminderSettings extends ConsumerWidget {
  const ReminderSettings({super.key});

  Future<void> _setEnabled(
    BuildContext context,
    WidgetRef ref,
    bool enabled,
  ) async {
    if (!enabled) {
      _set(ref, SettingKeys.notificationsEnabled, false);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final denied = AppLocalizations.of(context).notifyPermissionDenied;
    final allowed = await ref.read(reminderServiceProvider).requestPermission();
    if (!context.mounted) return;
    ref.invalidate(notificationsAllowedProvider);
    _set(ref, SettingKeys.notificationsEnabled, allowed);
    if (!allowed) messenger.showSnackBar(SnackBar(content: Text(denied)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(settingsProvider);
    final blocked =
        s.notificationsEnabled &&
        ref.watch(notificationsAllowedProvider).value == false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListHeading(l10n.notifyTitle),
        ListCard(
          children: [
            ListRow(
              title: l10n.notifyEnabled,
              chevron: false,
              onTap: () => _setEnabled(context, ref, !s.notificationsEnabled),
              trailing: Switch(
                value: s.notificationsEnabled,
                onChanged: (v) => _setEnabled(context, ref, v),
              ),
            ),
            if (s.notificationsEnabled)
              ListRow(
                title: l10n.notifyTime,
                value: ref.time(s.notificationTime),
                onTap: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: s.notificationTime,
                  );
                  if (time != null) {
                    _set(ref, SettingKeys.notificationTime, time);
                  }
                },
              ),
          ],
        ),
        if (blocked)
          Row(
            children: [
              Expanded(child: ListNote(l10n.notifyBlocked)),
              TextButton(
                onPressed: () => _setEnabled(context, ref, true),
                child: Text(l10n.notifyAllow),
              ),
            ],
          )
        else
          ListNote(l10n.settingsReminderNote),
      ],
    );
  }
}

/// Vertical gap between settings sections.
const settingsGap = SizedBox(height: AppSpacing.lg + 2);
