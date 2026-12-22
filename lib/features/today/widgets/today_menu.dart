import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../today_actions.dart';
import '../today_view.dart';
import 'log_sheet.dart';

enum _MenuAction { restFull, restNoNew, restUndo, log }

/// The Today overflow menu: rest today (fully or new memorization only),
/// cancel that rest, or log progress by hand.
class TodayMenu extends ConsumerWidget {
  const TodayMenu({super.key, required this.view});

  final TodayView? view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final view = this.view;
    final plan = view?.plan;
    final hasRest = view?.dateRestOn(view.today) != null;
    // Resting from new memorization means nothing with the whole Quran
    // memorized.
    final whole = ref.watch(wholeQuranMemorizedProvider);

    PopupMenuItem<_MenuAction> item(
      _MenuAction value,
      String title, [
      String? hint,
    ]) => PopupMenuItem(
      value: value,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title),
          if (hint != null)
            Text(hint, style: TextStyle(fontSize: 12, color: c.muted)),
        ],
      ),
    );

    return PopupMenuButton<_MenuAction>(
      tooltip: l10n.todayOptions,
      enabled: view != null,
      position: PopupMenuPosition.under,
      onSelected: (action) {
        final actions = ref.read(todayActionsProvider);
        switch (action) {
          case _MenuAction.restFull:
            actions.setRest(plan!, view!.today, RestScope.all);
          case _MenuAction.restNoNew:
            actions.setRest(plan!, view!.today, RestScope.newOnly);
          case _MenuAction.restUndo:
            actions.clearRest(plan!, view!.today);
          case _MenuAction.log:
            showLogSheet(context, ref, view!.today);
        }
      },
      itemBuilder: (_) => [
        if (plan != null && !hasRest) ...[
          item(_MenuAction.restFull, l10n.menuRestFull, l10n.menuRestFullHint),
          if (!whole)
            item(
              _MenuAction.restNoNew,
              l10n.menuRestNoNew,
              l10n.menuRestNoNewHint,
            ),
        ],
        if (plan != null && hasRest)
          item(_MenuAction.restUndo, l10n.menuRestUndo),
        item(_MenuAction.log, l10n.menuLog),
      ],
      // A 48dp tap target around the 44dp circle.
      child: SizedBox.square(
        dimension: 48,
        child: Center(
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c.surface,
              shape: BoxShape.circle,
              border: Border.all(color: c.line),
            ),
            child: Icon(Icons.more_horiz, color: c.ink, size: 20),
          ),
        ),
      ),
    );
  }
}
