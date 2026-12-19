import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../data/providers.dart';
import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/bottom_inset.dart';
import '../../shared/widgets/section_header.dart';
import 'progress_view.dart';
import 'widgets/activity_bars.dart';
import 'widgets/state_distribution.dart';

/// Opens the detailed stats page.
void openStats(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const StatsScreen()));

/// Detailed stats: totals, recent activity, state distribution and the
/// estimated completion date. The estimate is off by default; its card then
/// offers to turn it on.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(progressViewProvider);
    final showEstimate = ref.watch(
      settingsProvider.select((s) => s.estimatedCompletion),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.statsTitle)),
      body: view.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (view) => ListView(
          padding: withBottomInset(
            context,
            const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
          ),
          children: [
            SectionHeader(
              title: l10n.statsTotalTitle,
              subtitle: l10n.statsTotalSubtitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            _Totals(view: view),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: l10n.statsActivityTitle,
              subtitle: l10n.statsActivitySubtitle,
            ),
            const SizedBox(height: AppSpacing.sm),
            _Card(child: ActivityBars(weeks: view.recentWeeks())),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: l10n.statsStatesTitle,
              subtitle: l10n.statsStatesSubtitle,
              info: l10n.statsStatesInfo,
            ),
            const SizedBox(height: AppSpacing.sm),
            _Card(child: StateDistribution(view: view)),
            const SizedBox(height: AppSpacing.xxl),
            SectionHeader(
              title: l10n.statsEstimateTitle,
              info: l10n.statsEstimateInfo,
            ),
            const SizedBox(height: AppSpacing.sm),
            showEstimate
                ? _Card(child: _Estimate(view: view))
                : const _EstimateHidden(),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.muted = false});

  final Widget child;

  /// A quieter card for content that is turned off.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: muted ? null : c.surface,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
      ),
      child: child,
    );
  }
}

class _Totals extends ConsumerWidget {
  const _Totals({required this.view});

  final ProgressView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final digits = ref.digits;
    final pages = roundPagesForDisplay(view.memorizedPages);
    final tiles = [
      (ref.number(view.memorizedAyahs), l10n.statsAyahs(view.memorizedAyahs)),
      (formatDecimal(pages, digits), l10n.statsPages(pages)),
      (
        l10n.percent(formatDecimal(view.memorizedShare * 100, digits)),
        l10n.statsShare,
      ),
      (formatDecimal(view.juzEquivalent, digits), l10n.statsJuz),
    ];
    Widget tile((String, String) t) => Expanded(
      child: _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.$1,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            Text(
              t.$2,
              style: TextStyle(fontSize: 12, color: context.colors.muted),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            tile(tiles[0]),
            const SizedBox(width: AppSpacing.sm),
            tile(tiles[1]),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            tile(tiles[2]),
            const SizedBox(width: AppSpacing.sm),
            tile(tiles[3]),
          ],
        ),
      ],
    );
  }
}

class _Estimate extends ConsumerWidget {
  const _Estimate({required this.view});

  final ProgressView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final track = view.plan.newTrack;
    final String text;
    if (!view.hasPlan || !track.enabled) {
      text = l10n.statsEstimateOff;
    } else if (view.memorizedAyahs == Quran.ayahCount) {
      text = l10n.statsEstimateDone;
    } else {
      final date = view.estimatedCompletion();
      text = date == null
          ? l10n.statsEstimateFar
          : l10n.statsEstimateDate(ref.dateFormatter(context).full(date));
    }
    return Text(text, style: const TextStyle(fontSize: 15, height: 1.7));
  }
}

/// The estimate card while the estimate is turned off: a short note and a
/// button that turns it on after a confirmation.
class _EstimateHidden extends ConsumerWidget {
  const _EstimateHidden();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return _Card(
      muted: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statsEstimateHidden,
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              color: context.colors.muted,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => _confirmShowEstimate(context, ref),
            child: Text(l10n.statsEstimateShow),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmShowEstimate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.statsEstimateConfirmTitle),
        content: Text(
          l10n.statsEstimateConfirmBody(
            l10n.tabMore,
            l10n.settingsMemorization,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.statsEstimateConfirmAction),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(settingsProvider.notifier)
        .set(SettingKeys.estimatedCompletion, true);
  }
}
