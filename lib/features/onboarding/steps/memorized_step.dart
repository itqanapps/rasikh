import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/choice_card.dart';
import '../../../shared/widgets/quran_text.dart';
import '../../../shared/widgets/range_picker_sheet.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';

enum _PickBy { juz, surah }

/// Step 2: what is memorized already, by juz, surah or custom ranges, and
/// how well it is known.
class MemorizedStep extends ConsumerStatefulWidget {
  const MemorizedStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  ConsumerState<MemorizedStep> createState() => _MemorizedStepState();
}

class _MemorizedStepState extends ConsumerState<MemorizedStep> {
  _PickBy _by = _PickBy.juz;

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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final byJuz = _by == _PickBy.juz;

    return OnboardingPage(
      title: l10n.importTitle,
      subtitle: l10n.importSubtitle,
      body: [
        SegmentedControl<_PickBy>(
          segments: [
            Segment(_PickBy.juz, l10n.importByJuz),
            Segment(_PickBy.surah, l10n.importBySurah),
          ],
          selected: _by,
          onChanged: (by) => setState(() => _by = by),
        ),
        GridView.count(
          crossAxisCount: byJuz ? 6 : 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: byJuz ? 8 : 4,
          crossAxisSpacing: byJuz ? 8 : 4,
          childAspectRatio: byJuz ? 1.0 : 0.95,
          children: [
            for (var n = 1; n <= (byJuz ? 30 : 114); n++)
              _Cell(
                label: ref.number(n),
                semantics: byJuz
                    ? l10n.juzCell(ref.number(n))
                    : l10n.surahCell(ref.number(n), surahName(n)),
                large: byJuz,
                selected: byJuz
                    ? draft.juz.contains(n)
                    : draft.surahs.contains(n),
                onTap: byJuz
                    ? () => controller.toggleJuz(n)
                    : () => controller.toggleSurah(n),
              ),
          ],
        ),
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
        Text(
          l10n.importStrengthTitle,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: c.muted,
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ChoiceCard(
                title: l10n.importSolid,
                description: l10n.importSolidHint,
                selected: draft.strength == Strength.solid,
                onTap: () => controller.setStrength(Strength.solid),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ChoiceCard(
                title: l10n.importWeak,
                description: l10n.importWeakHint,
                selected: draft.strength == Strength.weak,
                onTap: () => controller.setStrength(Strength.weak),
              ),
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

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    required this.semantics,
    required this.large,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semantics;
  final bool large;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semantics,
      selected: selected,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: selected ? c.mapEstablished : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(large ? 12 : 7),
          side: BorderSide(color: selected ? c.mapEstablished : c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: large ? 15 : 11,
                fontWeight: FontWeight.w600,
                color: selected ? c.surface : c.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
