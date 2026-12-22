import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/typography.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/format/ranges.dart';
import '../../../shared/widgets/range_picker_sheet.dart';
import '../today_actions.dart';
import '../today_view.dart';

/// Lets the user record what they actually did for [task] (less or more
/// than suggested) and records it.
Future<void> showAdjustSheet(
  BuildContext context,
  WidgetRef ref,
  TodayView view,
  Task task,
) async {
  final l10n = AppLocalizations.of(context);
  final suggestion = ref.rangeFormatter(context).ranges(task.ranges);
  final span = AyahRange(task.ranges.first, task.ranges.last);
  final picked = await showRangePickerSheet(
    context,
    title: task.track == Track.newMemorization
        ? l10n.adjustTitleNew
        : l10n.adjustTitleRevision,
    subtitle: _SuggestionText(
      text: l10n.adjustSuggested(suggestion),
      range: suggestion,
    ),
    initial: span,
    suggested: span,
  );
  if (picked == null) return;
  // A task over several separate ranges keeps only its own material.
  var actual = RangeSet.single(picked);
  if (task.ranges.ranges.length > 1) {
    final inTask = actual.intersect(task.ranges);
    if (inTask.isNotEmpty) actual = inTask;
  }
  await ref
      .read(todayActionsProvider)
      .complete(task, view.today, actual: actual);
}

/// The suggestion sentence with the range set in the Quran font (Arabic UI
/// only; transliterated ranges are plain UI text).
class _SuggestionText extends StatelessWidget {
  const _SuggestionText({required this.text, required this.range});

  final String text;
  final String range;

  @override
  Widget build(BuildContext context) {
    final at = text.indexOf(range);
    if (at < 0 || !AppLocalizations.of(context).arabicSurahNames) {
      return Text(text);
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, at)),
          TextSpan(
            text: range,
            style: AppTextStyles.quran(context, fontSize: 16),
          ),
          TextSpan(text: text.substring(at + range.length)),
        ],
      ),
    );
  }
}
