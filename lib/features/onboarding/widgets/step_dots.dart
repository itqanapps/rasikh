import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/format/formatters.dart';

/// Setup progress: one short bar per step, filled up to the current one.
class StepDots extends ConsumerWidget {
  const StepDots({super.key, required this.step, required this.total});

  /// Current step, 1-based.
  final int step;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    return Semantics(
      label: AppLocalizations.of(context)
          .onboardingStep(ref.number(step), ref.number(total)),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          for (var i = 1; i <= total; i++)
            Container(
              width: 18,
              height: 6,
              decoration: BoxDecoration(
                color: i <= step ? c.primary : c.separator,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
        ],
      ),
    );
  }
}
