import 'package:rasikh_core/rasikh_core.dart';

import '../../data/settings.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/digits.dart';
import '../../shared/format/ranges.dart';
import '../progress/progress_view.dart';
import '../progress/widgets/map_style.dart';

/// Item states in the order of the Stats state distribution.
const widgetProgressOrder = [
  ItemState.established,
  ItemState.consolidating,
  ItemState.due,
  ItemState.notStarted,
];

/// The Progress widget's part of the snapshot: pages per state of the
/// whole mushaf, as on the Stats page, with every text already localized.
/// `pages` per state is the raw amount the chart is drawn from; `text` is
/// the shown count.
Map<String, Object?> buildWidgetProgress({
  required ProgressView view,
  required AppSettings settings,
  required AppLocalizations l10n,
}) {
  final digits = settings.digits;
  final ranges = RangeFormatter(l10n, digits);
  final empty = view.memorizedPages <= 0;
  final states = [
    for (final s in widgetProgressOrder)
      {
        'state': _stateId(s),
        'label': l10n.unitStateLabel(unitStateOf(s)),
        'pages': view.pagesIn(s),
        'text': ranges.pageCount(view.pagesIn(s)),
      },
  ];
  final memorized = formatDecimal(
    roundPagesForDisplay(view.memorizedPages),
    digits,
  );
  return {
    'empty': empty,
    'title': l10n.widgetProgressTitle,
    'pages': l10n.widgetProgressPages(
      memorized,
      ranges.pageCount(view.layout.pageCount.toDouble()),
    ),
    'percent': l10n.percent(formatDecimal(view.memorizedShare * 100, digits)),
    'share': l10n.statsShare,
    'shareMemorized': l10n.widgetProgressShareMemorized,
    'states': states,
    'description': empty
        ? l10n.widgetProgressNothing
        : l10n.widgetProgressChart(
            states
                .map((s) => '${s['label']} ${s['text']}')
                .join(l10n.widgetListSeparator),
          ),
    'emptyBody': l10n.widgetProgressEmpty,
    'emptyShort': l10n.widgetProgressEmptyShort,
    'action': l10n.widgetProgressAction,
  };
}

String _stateId(ItemState state) => switch (state) {
  ItemState.established => 'established',
  ItemState.consolidating => 'consolidating',
  ItemState.due => 'due',
  ItemState.notStarted => 'notStarted',
};
