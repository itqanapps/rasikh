import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/clock.dart';
import '../../app/theme/tokens.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/dates.dart';
import '../../shared/widgets/app_sheet.dart';
import '../../shared/widgets/choice_card.dart';
import '../../shared/widgets/number_stepper.dart';
import 'settings_sections.dart';

/// Picks the UI language.
Future<void> showLanguageSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final l10n = AppLocalizations.of(context);
      final current = ref.watch(settingsProvider.select((s) => s.language));
      return SheetScaffold(
        title: l10n.welcomeLanguage,
        body: Column(
          children: [
            for (final (lang, name) in [
              (AppLanguage.ar, l10n.languageArabic),
              (AppLanguage.en, l10n.languageEnglish),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ChoiceCard(
                  radio: true,
                  title: name,
                  selected: lang == current,
                  onTap: () {
                    ref
                        .read(settingsProvider.notifier)
                        .set(SettingKeys.language, lang);
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      );
    },
  ),
);

/// Picks the first day of the week.
Future<void> showWeekStartSheet(BuildContext context) => showAppSheet<void>(
  context,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final l10n = AppLocalizations.of(context);
      final current = ref.watch(settingsProvider.select((s) => s.weekStart));
      return SheetScaffold(
        title: l10n.settingsWeekStart,
        body: Column(
          children: [
            for (final day in const [
              DateTime.saturday,
              DateTime.sunday,
              DateTime.monday,
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ChoiceCard(
                  radio: true,
                  title: weekdayName(l10n, day),
                  selected: day == current,
                  onTap: () {
                    ref
                        .read(settingsProvider.notifier)
                        .set(SettingKeys.weekStart, day);
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      );
    },
  ),
);

/// Adjusts the Hijri date by up to two days, showing today's date as it
/// would appear.
Future<void> showHijriOffsetSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const _HijriOffsetSheet());

class _HijriOffsetSheet extends ConsumerWidget {
  const _HijriOffsetSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final offset = settings.hijriOffset;
    final preview = DateFormatter(
      l10n: l10n,
      digits: settings.digits,
      hijriOffset: offset,
    ).full(ref.watch(todayProvider));
    return SheetScaffold(
      title: l10n.settingsHijriOffset,
      subtitle: Text(l10n.settingsHijriOffsetSheet),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NumberStepper(
            label: l10n.hijriOffsetDays,
            value: offset,
            min: -2,
            max: 2,
            onChanged: (v) => ref
                .read(settingsProvider.notifier)
                .set(SettingKeys.hijriOffset, v),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.hijriOffsetPreview(preview),
            style: const TextStyle(fontSize: 14, height: 1.6),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}
