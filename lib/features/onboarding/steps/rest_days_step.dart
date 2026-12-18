import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/providers.dart';
import '../../../l10n/app_localizations.dart';
import '../onboarding_controller.dart';
import '../widgets/onboarding_page.dart';

/// Step 5: weekly rest days (more kinds of rest days live in Plan).
class RestDaysStep extends ConsumerWidget {
  const RestDaysStep({super.key, required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingProvider);
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    final names = DateFormat('EEEE', l10n.localeName);
    // 2024-01-01 was a Monday (ISO weekday 1).
    String name(int weekday) => names.format(DateTime(2024, 1, weekday));

    return OnboardingPage(
      title: l10n.restTitle,
      subtitle: l10n.restSubtitle,
      body: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < 7; i++)
              Builder(
                builder: (context) {
                  final weekday = (weekStart - 1 + i) % 7 + 1;
                  return FilterChip(
                    label: Text(name(weekday)),
                    selected: draft.restWeekdays.contains(weekday),
                    onSelected: (_) => ref
                        .read(onboardingProvider.notifier)
                        .toggleRestDay(weekday),
                  );
                },
              ),
          ],
        ),
      ],
      footer: [OnboardingButton(label: l10n.onboardingNext, onPressed: onNext)],
    );
  }
}
