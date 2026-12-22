import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/number_stepper.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/surah_picker.dart';

/// Picks the ayah where new memorization starts; returns its global index.
Future<int?> showStartPointSheet(
  BuildContext context, {
  required int initial,
}) => showAppSheet<int>(
  context,
  builder: (_) => _StartPointSheet(initial: AyahRef.fromIndex(initial)),
);

class _StartPointSheet extends StatefulWidget {
  const _StartPointSheet({required this.initial});

  final AyahRef initial;

  @override
  State<_StartPointSheet> createState() => _StartPointSheetState();
}

class _StartPointSheetState extends State<_StartPointSheet> {
  late int _surah = widget.initial.surah;
  late int _ayah = widget.initial.ayah;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetScaffold(
      title: l10n.newStartTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: () async {
              final surah = await showSurahPicker(context, selected: _surah);
              if (surah != null) {
                setState(() {
                  _surah = surah;
                  _ayah = 1;
                });
              }
            },
            style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
            child: Row(
              children: [
                Text(l10n.rangeSurah),
                const Spacer(),
                QuranText(l10n.surahName(_surah), fontSize: 20, bold: true),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          NumberStepper(
            label: l10n.rangeFromAyah,
            value: _ayah,
            min: 1,
            max: Quran.surah(_surah).ayahCount,
            onChanged: (v) => setState(() => _ayah = v),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, AyahRef(_surah, _ayah).index),
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          child: Text(l10n.save),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
