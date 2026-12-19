import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/directional_chevron.dart';
import '../../shared/widgets/segmented_control.dart';
import 'mark_memorized_screen.dart';
import 'progress_view.dart';
import 'stats_screen.dart';
import 'widgets/memorization_map.dart';
import 'widgets/unit_sheet.dart';

/// Which division the map shows; surah by default.
final mapDivisionProvider = NotifierProvider<MapDivision, QuranDivision>(
  MapDivision.new,
);

class MapDivision extends Notifier<QuranDivision> {
  @override
  QuranDivision build() => QuranDivision.surah;

  void select(QuranDivision division) => state = division;
}

/// The map state picked in the legend to highlight, if any.
final mapHighlightProvider = NotifierProvider<MapHighlight, UnitState?>(
  MapHighlight.new,
);

class MapHighlight extends Notifier<UnitState?> {
  @override
  UnitState? build() => null;

  void select(UnitState? state) => this.state = state;
}

/// The Progress tab: summary, memorization map and a link to the stats.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(progressViewProvider);
    final division = ref.watch(mapDivisionProvider);
    final highlight = ref.watch(mapHighlightProvider);
    final c = context.colors;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: view.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('$error')),
          data: (view) => ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 16),
            children: [
              Text(l10n.tabProgress, style: AppTextStyles.screenTitle(context)),
              const SizedBox(height: AppSpacing.md),
              if (view.memorizedAyahs == 0)
                const _EmptyNote()
              else
                _SummaryTiles(view: view),
              const SizedBox(height: 14),
              SegmentedControl<QuranDivision>(
                segments: [
                  Segment(QuranDivision.surah, l10n.mapBySurah),
                  Segment(QuranDivision.juz, l10n.mapByJuz),
                  Segment(QuranDivision.hizb, l10n.mapByHizb),
                ],
                selected: division,
                onChanged: ref.read(mapDivisionProvider.notifier).select,
              ),
              const SizedBox(height: 4),
              MapLegend(
                selected: highlight,
                onSelect: ref.read(mapHighlightProvider.notifier).select,
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: c.surface,
                  border: Border.all(color: c.line),
                  borderRadius: BorderRadius.circular(AppRadii.cardSmall),
                ),
                child: MemorizationMap(
                  view: view,
                  division: division,
                  highlight: highlight,
                  onTap: (unit) =>
                      showUnitSheet(context, division: division, unit: unit),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              InkWell(
                onTap: () => openStats(context),
                borderRadius: BorderRadius.circular(AppRadii.button),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.statsDetailed,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c.primary,
                            ),
                          ),
                        ),
                        DirectionalChevron(color: c.primary, size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown instead of the summary while nothing is memorized.
class _EmptyNote extends StatelessWidget {
  const _EmptyNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: c.primarySoft,
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.progressEmpty,
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: Color.lerp(c.primary, c.ink, 0.35),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () => openMarkMemorized(context),
            child: Text(l10n.progressEmptyAction),
          ),
        ],
      ),
    );
  }
}

class _SummaryTiles extends ConsumerWidget {
  const _SummaryTiles({required this.view});

  final ProgressView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final digits = ref.digits;
    final percent = ref.number((view.memorizedShare * 100).round());
    final consolidating = view.pagesIn(ItemState.consolidating);
    final due = view.pagesIn(ItemState.due);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Tile(
            value: formatDecimal(view.juzEquivalent, digits),
            label: l10n.summaryJuz(percent),
          ),
          const SizedBox(width: AppSpacing.sm),
          _Tile(
            value: formatDecimal(roundPagesForDisplay(consolidating), digits),
            label: l10n.summaryConsolidating,
          ),
          const SizedBox(width: AppSpacing.sm),
          _Tile(
            value: formatDecimal(roundPagesForDisplay(due), digits),
            label: l10n.summaryDue,
            // Attention, never alarm: a darker shade of the due color.
            color: due > 0 ? Color.lerp(c.due, c.ink, 0.25) : null,
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label, this.color});

  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Expanded(
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color ?? c.ink,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: c.muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
