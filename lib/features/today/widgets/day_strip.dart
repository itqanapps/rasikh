import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/dates.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/track_dot.dart';
import '../today_controller.dart';
import '../today_view.dart';

/// Seven days around today (three before, three after), swipeable by week.
///
/// Past days show what was done, future days what is planned (lighter),
/// rest days a calm leaf. Empty days stay empty.
class DayStrip extends ConsumerStatefulWidget {
  const DayStrip({super.key, required this.view});

  final TodayView view;

  /// Weeks reachable before and after the current one.
  static const pastWeeks = 52;
  static const futureWeeks = 2;

  @override
  ConsumerState<DayStrip> createState() => _DayStripState();
}

class _DayStripState extends ConsumerState<DayStrip> {
  final _controller = PageController(initialPage: DayStrip.pastWeeks);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(selectedDayProvider, (_, selected) {
      if (selected == null &&
          _controller.hasClients &&
          _controller.page?.round() != DayStrip.pastWeeks) {
        _controller.animateToPage(
          DayStrip.pastWeeks,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
    final dates = ref.dateFormatter(context);
    final both = dates.secondaryDayNumber(widget.view.today) != null;
    return Semantics(
      label: AppLocalizations.of(context).daysLabel,
      container: true,
      child: SizedBox(
        height: both ? 84 : 72,
        child: PageView.builder(
          controller: _controller,
          itemCount: DayStrip.pastWeeks + DayStrip.futureWeeks + 1,
          itemBuilder: (context, page) {
            final center = widget.view.today.addDays(
              7 * (page - DayStrip.pastWeeks),
            );
            return Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
              child: Row(
                children: [
                  for (var i = -3; i <= 3; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: _DayCell(
                          view: widget.view,
                          date: center.addDays(i),
                          dates: dates,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DayCell extends ConsumerWidget {
  const _DayCell({required this.view, required this.date, required this.dates});

  final TodayView view;
  final LocalDate date;
  final DateFormatter dates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    final kind = view.kind(date);
    final selected = (ref.watch(selectedDayProvider) ?? view.today) == date;
    final rest = view.restScope(date) == RestScope.all;
    // A rest day shows a leaf, plus anything recorded on it anyway.
    final marks = rest ? view.recordedMarks(date) : view.marks(date);
    final secondary = dates.secondaryDayNumber(date);
    final muted = TextStyle(color: c.muted, height: 1.2);

    return Opacity(
      opacity: kind == DayKind.future || rest ? 0.75 : 1,
      child: Semantics(
        selected: selected,
        button: true,
        label: [
          if (kind == DayKind.today) l10n.tabToday,
          dates.short(date),
          if (rest) l10n.restDayTitle,
        ].join(l10n.listSeparator),
        excludeSemantics: true,
        child: Material(
          color: selected || kind == DayKind.today
              ? c.surface
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.dayCell),
            side: selected
                ? BorderSide(color: c.primary, width: 1.5)
                : BorderSide(
                    color: kind == DayKind.today ? c.line : Colors.transparent,
                  ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ref.read(selectedDayProvider.notifier).select(date),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  dates.weekdayShort(date),
                  style: muted.copyWith(fontSize: 11),
                  maxLines: 1,
                ),
                Text(
                  dates.dayNumber(date),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                    height: 1.3,
                  ),
                ),
                if (secondary != null)
                  Text(secondary, style: muted.copyWith(fontSize: 10)),
                const SizedBox(height: 2),
                SizedBox(
                  height: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (rest)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: Icon(
                            Icons.eco_outlined,
                            size: 10,
                            color: c.muted,
                          ),
                        ),
                      for (final m in marks)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1.5),
                          child: TrackDot(m.track, filled: m.done),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
