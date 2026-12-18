import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/plan_text.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../today_actions.dart';
import '../today_view.dart';

/// Explains what putting [task] off means for its track (and, for far
/// revision, the plan's missed-day policy); records "not today" if the
/// user confirms.
Future<void> confirmNotToday(
  BuildContext context,
  WidgetRef ref,
  TodayView view,
  Task task,
) async {
  final l10n = AppLocalizations.of(context);
  final body = switch (task.track) {
    Track.newMemorization => l10n.skipBodyNew,
    Track.near => l10n.skipBodyNear,
    Track.far => switch (view.plan?.missedPolicy ?? MissedPolicy.shift) {
      MissedPolicy.shift => l10n.skipBodyFarShift,
      MissedPolicy.spread => l10n.skipBodyFarSpread,
      MissedPolicy.skip => l10n.skipBodyFarSkip,
    },
  };
  final confirmed = await showAppSheet<bool>(
    context,
    builder: (context) {
      final c = context.colors;
      return SheetScaffold(
        title: l10n.skipTitle(l10n.trackName(task.track)),
        subtitle: Text(body, style: TextStyle(color: c.inkSoft, fontSize: 14)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              minimumSize: const Size(64, 48),
              backgroundColor: c.ink,
              foregroundColor: c.background,
            ),
            child: Text(l10n.skipConfirm),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            child: Text(l10n.cancel),
          ),
        ],
      );
    },
  );
  if (confirmed ?? false) {
    await ref.read(todayActionsProvider).skip(task, view.today);
  }
}
