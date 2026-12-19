import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../progress_view.dart';
import 'map_style.dart';

/// How the mushaf divides into item states, as one stacked bar with a
/// page count per state.
class StateDistribution extends ConsumerWidget {
  const StateDistribution({super.key, required this.view});

  final ProgressView view;

  static const _order = [
    ItemState.established,
    ItemState.consolidating,
    ItemState.due,
    ItemState.notStarted,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final fmt = ref.rangeFormatter(context);
    final total = view.layout.pageCount.toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            height: 14,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final s in _order)
                  if (view.pagesIn(s) > 0)
                    Expanded(
                      flex: (view.pagesIn(s) / total * 1000).round().clamp(
                        1,
                        1000,
                      ),
                      child: ColoredBox(
                        color: unitStateColor(c, unitStateOf(s)),
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (final s in _order)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: unitStateColor(c, unitStateOf(s)),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.unitStateLabel(unitStateOf(s)),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                Text(
                  fmt.pageCount(view.pagesIn(s)),
                  style: TextStyle(fontSize: 14, color: c.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
