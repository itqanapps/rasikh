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
import '../../../shared/widgets/segmented_control.dart';
import '../import_portion.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';

/// Step 2b: how well each memorized portion is known, with a shortcut to
/// mark them all at once. Shown only when something was marked.
class StrengthStep extends ConsumerWidget {
  const StrengthStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final controller = ref.read(onboardingProvider.notifier);
    final c = context.colors;
    final all = draft.commonStrength;
    final portions = draft.portions.keys.toList()
      ..sort((a, b) => a.range.start.compareTo(b.range.start));
    final heading = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: c.muted,
    );

    return OnboardingPage(
      title: l10n.importStrengthTitle,
      subtitle: l10n.strengthSubtitle,
      body: [
        Text(l10n.strengthAll, style: heading),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ChoiceCard(
                title: l10n.importSolid,
                description: l10n.importSolidHint,
                selected: all == Strength.solid,
                onTap: () => controller.setAllStrengths(Strength.solid),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: ChoiceCard(
                title: l10n.importWeak,
                description: l10n.importWeakHint,
                selected: all == Strength.weak,
                onTap: () => controller.setAllStrengths(Strength.weak),
              ),
            ),
          ],
        ),
        Text(l10n.strengthEach, style: heading),
        Card(
          child: Column(
            children: [
              for (final (i, p) in portions.indexed) ...[
                if (i > 0) Divider(height: 1, color: c.line),
                _PortionRow(
                  portion: p,
                  strength: draft.portions[p]!,
                  onChanged: (s) => controller.setStrength(p, s),
                ),
              ],
            ],
          ),
        ),
      ],
      footer: [
        Text(
          l10n.strengthSummary(
            ref.number(draft.countOf(Strength.solid)),
            ref.number(draft.countOf(Strength.weak)),
          ),
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: c.muted),
        ),
        OnboardingButton(label: l10n.onboardingNext, onPressed: onNext),
      ],
    );
  }
}

class _PortionRow extends ConsumerWidget {
  const _PortionRow({
    required this.portion,
    required this.strength,
    required this.onChanged,
  });

  final ImportPortion portion;
  final Strength strength;
  final ValueChanged<Strength> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final Widget label = switch (portion.kind) {
      PortionKind.juz => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.juzCell(ref.number(portion.number!)),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          QuranText(
            l10n.surahName(juzFirstSurah(portion.number!)),
            fontSize: 14,
            color: c.muted,
          ),
        ],
      ),
      PortionKind.surah => QuranText(
        l10n.surahName(portion.number!),
        fontSize: 18,
        bold: true,
      ),
      PortionKind.range => QuranText(
        ref.rangeFormatter(context).range(portion.custom!),
        fontSize: 16,
        bold: true,
      ),
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 8, 6),
      child: Row(
        children: [
          Expanded(child: label),
          SizedBox(
            width: 190,
            child: SegmentedControl<Strength>(
              dense: true,
              segments: [
                Segment(Strength.solid, l10n.importSolid),
                Segment(Strength.weak, l10n.importWeak),
              ],
              selected: strength,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
