import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/clock.dart';
import '../../app/theme/typography.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/formatters.dart';
import '../tour/tour_controller.dart';
import 'today_controller.dart';
import 'widgets/day_details.dart';
import 'widgets/day_strip.dart';
import 'widgets/reminder_note.dart';
import 'widgets/today_content.dart';
import 'widgets/today_menu.dart';

/// The Today tab: date, day strip and today's tasks (or the picked day).
class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(todayViewProvider);
    final today = ref.watch(todayProvider);
    final selected = ref.watch(selectedDayProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref.dateFormatter(context).full(today),
                          style: TextStyle(
                            fontSize: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        Text(
                          l10n.tabToday,
                          style: AppTextStyles.screenTitle(context),
                        ),
                      ],
                    ),
                  ),
                  TodayMenu(view: view.value),
                ],
              ),
            ),
            Expanded(
              child: view.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('$error')),
                data: (view) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: KeyedSubtree(
                        key: ref.watch(tourKeysProvider).dayStrip,
                        child: DayStrip(view: view),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          20,
                          4,
                          20,
                          16,
                        ),
                        children: [
                          if (selected == null) ...[
                            const ReminderWipedNote(),
                            TodayContent(view: view),
                          ] else
                            DayDetails(view: view, date: selected),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
