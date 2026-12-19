import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../data/providers.dart';
import '../../../data/settings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_mark.dart';
import '../../../shared/widgets/segmented_control.dart';
import '../widgets/onboarding_page.dart';

/// Step 1: welcome and language.
class WelcomeStep extends ConsumerWidget {
  const WelcomeStep({super.key, required this.onNext, required this.onSkipAll});

  final VoidCallback onNext;
  final VoidCallback onSkipAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.7,
    );
    return OnboardingPage(
      body: [
        const SizedBox(height: AppSpacing.xxl),
        Center(child: AppMark(size: 88, semanticLabel: l10n.appTitle)),
        Text(
          l10n.appTitle,
          textAlign: TextAlign.center,
          style: AppTextStyles.screenTitle(context).copyWith(fontSize: 34),
        ),
        Text(l10n.welcomeTagline, textAlign: TextAlign.center, style: muted),
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.welcomeLanguage,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        // Fixed right-to-left order (Arabic on the right) so the options
        // stay in place when the UI direction changes with the language.
        Directionality(
          textDirection: TextDirection.rtl,
          child: SegmentedControl<AppLanguage>(
            segments: [
              Segment(AppLanguage.ar, l10n.languageArabic),
              Segment(AppLanguage.en, l10n.languageEnglish),
            ],
            selected: language,
            onChanged: (lang) => ref
                .read(settingsProvider.notifier)
                .set(SettingKeys.language, lang),
          ),
        ),
        Text(l10n.welcomeHint, style: muted),
      ],
      footer: [
        OnboardingButton(label: l10n.welcomeStart, onPressed: onNext),
        TextButton(onPressed: onSkipAll, child: Text(l10n.welcomeSkipSetup)),
      ],
    );
  }
}
