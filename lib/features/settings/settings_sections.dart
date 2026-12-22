import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/list_card.dart';
import '../../shared/widgets/segmented_control.dart';
import '../widgets/widget_bridge.dart';
import 'settings_sheets.dart';

/// Stores a setting.
void _set<T>(WidgetRef ref, Setting<T> setting, T value) =>
    ref.read(settingsProvider.notifier).set(setting, value);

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
            SegmentedRow(
              title: l10n.settingsDigits,
              width: 120,
              segments: const [
                Segment(DigitStyle.arabicIndic, '١٢٣'),
                Segment(DigitStyle.western, '123'),
              ],
              selected: s.digits,
              onChanged: (v) => _set(ref, SettingKeys.digits, v),
            ),
            SegmentedRow(
              title: l10n.settingsTheme,
              width: 180,
              segments: [
                Segment(ThemeMode.system, l10n.themeSystem),
                Segment(ThemeMode.light, l10n.themeLight),
                Segment(ThemeMode.dark, l10n.themeDark),
              ],
              selected: s.themeMode,
              onChanged: (v) => _set(ref, SettingKeys.themeMode, v),
            ),
            if (ref.watch(widgetDynamicColorsSupportedProvider).value ?? false)
              ListRow(
                title: l10n.settingsWidgetColors,
                subtitle: l10n.settingsWidgetColorsHint,
                chevron: false,
                onTap: () => _set(
                  ref,
                  SettingKeys.widgetDynamicColors,
                  !s.widgetDynamicColors,
                ),
                trailing: Switch(
                  value: s.widgetDynamicColors,
                  onChanged: (v) =>
                      _set(ref, SettingKeys.widgetDynamicColors, v),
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
            SegmentedRow(
              title: l10n.settingsCalendar,
              width: 220,
              segments: [
                Segment(CalendarDisplay.hijri, l10n.calendarHijriName),
                Segment(CalendarDisplay.gregorian, l10n.calendarGregorianName),
                Segment(CalendarDisplay.both, l10n.calendarBoth),
              ],
              selected: s.calendarDisplay,
              onChanged: (v) => _set(ref, SettingKeys.calendarDisplay, v),
            ),
            if (s.calendarDisplay == CalendarDisplay.both)
              SegmentedRow(
                title: l10n.settingsPrimaryCalendar,
                subtitle: l10n.settingsPrimaryCalendarHint,
                width: 130,
                segments: [
                  Segment(CalendarSystem.hijri, l10n.calendarHijriDefinite),
                  Segment(
                    CalendarSystem.gregorian,
                    l10n.calendarGregorianDefinite,
                  ),
                ],
                selected: s.primaryCalendar,
                onChanged: (v) => _set(ref, SettingKeys.primaryCalendar, v),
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

/// Vertical gap between settings sections.
const settingsGap = SizedBox(height: AppSpacing.lg + 2);
