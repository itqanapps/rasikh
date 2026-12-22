import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/surah_search.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/range_picker_sheet.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../onboarding_controller.dart';
import '../widgets/juz_grid.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/surah_checklist.dart';
import '../widgets/whole_quran_card.dart';

enum _PickBy { juz, surah }

/// Step 2: what is memorized already: the whole Quran at once, or by juz,
/// by surah name or as custom ranges. How well each is known is asked in the next step.
class MemorizedStep extends ConsumerStatefulWidget {
  const MemorizedStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  ConsumerState<MemorizedStep> createState() => _MemorizedStepState();
}

class _MemorizedStepState extends ConsumerState<MemorizedStep> {
  _PickBy _by = _PickBy.juz;
  String _query = '';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _addRange() async {
    final range = await showRangePickerSheet(
      context,
      title: AppLocalizations.of(context).importCustomTitle,
      initial: Quran.surah(67).range,
    );
    if (range != null) {
      ref.read(onboardingProvider.notifier).addRange(range);
    }
  }

  String _summary(AppLocalizations l10n) {
    final d = ref.watch(onboardingProvider);
    if (d.wholeQuran) return l10n.importSelected(l10n.importWholeQuran);
    final parts = [
      if (d.juz.isNotEmpty)
        l10n.juzCount(d.juz.length, ref.number(d.juz.length)),
      if (d.surahs.isNotEmpty)
        l10n.surahCount(d.surahs.length, ref.number(d.surahs.length)),
      if (d.custom.isNotEmpty)
        l10n.rangeCount(d.custom.length, ref.number(d.custom.length)),
    ];
    return parts.isEmpty
        ? l10n.importNothing
        : l10n.importSelected(parts.join(l10n.listSeparator));
  }

  List<Widget> _surahs(AppLocalizations l10n) {
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);
    final search = TextField(
      controller: _search,
      decoration: InputDecoration(
        hintText: l10n.surahSearchHint,
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        isDense: true,
      ),
      onChanged: (q) => setState(() => _query = q),
    );
    if (_query.trim().isNotEmpty) {
      final found = [
        for (var s = 1; s <= Quran.surahCount; s++)
          if (surahMatches(_query, s)) s,
      ];
      return [
        search,
        if (found.isEmpty)
          Text(
            l10n.importNoMatch,
            textAlign: TextAlign.center,
            style: TextStyle(color: context.colors.muted),
          )
        else
          SurahChecklist(
            surahs: found,
            selected: draft.surahs,
            onToggle: controller.toggleSurah,
          ),
      ];
    }
    return [
      search,
      // One child per juz, so the long list is built as it scrolls.
      for (final juz in surahsByJuz.keys)
        SurahGroup(
          juz: juz,
          selected: draft.surahs,
          onToggle: controller.toggleSurah,
          onToggleAll: controller.toggleSurahs,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);

    return OnboardingPage(
      title: l10n.importTitle,
      subtitle: l10n.importSubtitle,
      body: [
        WholeQuranCard(
          selected: draft.wholeQuran,
          onToggle: controller.toggleWholeQuran,
        ),
        SegmentedControl<_PickBy>(
          segments: [
            Segment(_PickBy.juz, l10n.importByJuz),
            Segment(_PickBy.surah, l10n.importBySurah),
          ],
          selected: _by,
          onChanged: (by) => setState(() => _by = by),
        ),
        if (_by == _PickBy.juz)
          JuzGrid(selected: draft.juz, onToggle: controller.toggleJuz)
        else
          ..._surahs(l10n),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _addRange,
            style: TextButton.styleFrom(
              foregroundColor: c.primary,
              padding: EdgeInsets.zero,
            ),
            child: Text(l10n.importCustom),
          ),
        ),
        if (draft.custom.isNotEmpty)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final r in draft.custom)
                InputChip(
                  label: QuranText(fmt.range(r)),
                  deleteButtonTooltipMessage: l10n.removeRange,
                  onDeleted: () => controller.removeRange(r),
                ),
            ],
          ),
      ],
      footer: [
        Text(
          _summary(l10n),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
        OnboardingButton(label: l10n.onboardingNext, onPressed: widget.onNext),
        TextButton(
          onPressed: () {
            controller.clearImport();
            widget.onNext();
          },
          child: Text(l10n.importNone),
        ),
      ],
    );
  }
}
