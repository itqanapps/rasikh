import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/clock.dart';
import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';
import '../../../shared/widgets/app_sheet.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../plan_draft.dart';

/// Adds a one-off rest day (today or later) to the edited plan.
Future<void> showRestDateSheet(BuildContext context) =>
    showAppSheet<void>(context, builder: (_) => const _RestDateSheet());

class _RestDateSheet extends ConsumerStatefulWidget {
  const _RestDateSheet();

  @override
  ConsumerState<_RestDateSheet> createState() => _RestDateSheetState();
}

class _RestDateSheetState extends ConsumerState<_RestDateSheet> {
  late LocalDate _date = ref.read(todayProvider).addDays(1);
  late RestScope _scope = _scopeSetFor(_date) ?? RestScope.all;

  /// The scope of a one-off rest already set for [date] in the edited plan.
  RestScope? _scopeSetFor(LocalDate date) {
    for (final r in ref.read(editedPlanProvider)?.restDays ?? <RestDay>[]) {
      if (r.kind == DateRest(date)) return r.scope;
    }
    return null;
  }

  DateTime _dt(LocalDate d) => DateTime(d.year, d.month, d.day);

  Future<void> _pickDate() async {
    final today = ref.read(todayProvider);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dt(_date),
      firstDate: _dt(today),
      lastDate: _dt(today.addDays(730)),
    );
    if (picked == null || !mounted) return;
    final date = LocalDate.fromDateTime(picked);
    setState(() {
      _date = date;
      _scope = _scopeSetFor(date) ?? _scope;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final dates = ref.dateFormatter(context);
    return SheetScaffold(
      title: l10n.planRestDateTitle,
      subtitle: Text(l10n.planRestDateSubtitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.planRestDateLabel,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(dates.full(_date)),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.planRestDateScope,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: AppSpacing.xs),
          SegmentedControl<RestScope>(
            segments: [
              Segment(RestScope.all, l10n.restScopeAll),
              Segment(RestScope.newOnly, l10n.restScopeNewOnly),
            ],
            selected: _scope,
            onChanged: (s) => setState(() => _scope = s),
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () {
            ref.read(planDraftProvider.notifier).putDateRest(_date, _scope);
            Navigator.pop(context);
          },
          child: Text(l10n.planRestDateAdd),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
