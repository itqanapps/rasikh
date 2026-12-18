import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/range_picker.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../today_actions.dart';
import '../today_controller.dart';

/// Records memorization or revision by hand on [date].
Future<void> showLogSheet(
  BuildContext context,
  WidgetRef ref,
  LocalDate date,
) async {
  final result = await showAppSheet<(AyahRange, bool)>(
    context,
    builder: (_) => const _LogSheet(),
  );
  if (result == null) return;
  final (range, memorized) = result;
  await ref.read(todayActionsProvider).log(date, range, memorized: memorized);
}

class _LogSheet extends ConsumerStatefulWidget {
  const _LogSheet();

  @override
  ConsumerState<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends ConsumerState<_LogSheet> {
  bool _memorized = false;
  late AyahRange _range = _initial();

  /// Starts at today's new-memorization suggestion if there is one, else
  /// at the first surah.
  AyahRange _initial() {
    final view = ref.read(todayViewProvider).value;
    final task = view?.dayPlan?.taskFor(Track.newMemorization);
    return task == null
        ? Quran.surah(1).range
        : AyahRange(task.ranges.first, task.ranges.last);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetScaffold(
      title: l10n.logTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedControl<bool>(
            segments: [
              Segment(false, l10n.logRevised),
              Segment(true, l10n.logMemorized),
            ],
            selected: _memorized,
            onChanged: (v) => setState(() => _memorized = v),
          ),
          const SizedBox(height: AppSpacing.lg),
          RangePicker(initial: _range, onChanged: (r) => _range = r),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, (_range, _memorized)),
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          child: Text(l10n.save),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
