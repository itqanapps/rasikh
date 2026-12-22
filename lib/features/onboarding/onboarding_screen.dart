import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';
import '../../services/diagnostics/log_error.dart';
import '../../shared/format/plan_text.dart';
import '../../shared/widgets/directional_chevron.dart';
import '../../shared/widgets/snack.dart';
import 'onboarding_controller.dart';
import 'steps/memorized_step.dart';
import 'steps/new_step.dart';
import 'steps/notification_step.dart';
import 'steps/preset_step.dart';
import 'steps/recommended_step.dart';
import 'steps/rest_days_step.dart';
import 'steps/strength_step.dart';
import 'steps/welcome_step.dart';
import 'widgets/step_dots.dart';

/// First-run setup: six short steps, each skippable, ending on Today.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  var _step = OnboardingStep.welcome;
  var _busy = false;

  /// The steps shown for the answers so far: some appear only when they
  /// apply.
  List<OnboardingStep> get _flow {
    final draft = ref.read(onboardingProvider);
    return [
      for (final step in OnboardingStep.values)
        if (switch (step) {
          OnboardingStep.strength => draft.portions.isNotEmpty,
          OnboardingStep.newMemorization => !draft.wholeQuran,
          OnboardingStep.preset => draft.personalize,
          _ => true,
        })
          step,
    ];
  }

  void _go(int delta) {
    final flow = _flow;
    final i = flow.indexOf(_step) + delta;
    setState(() => _step = flow[i.clamp(0, flow.length - 1)]);
  }

  void _next() {
    if (_step == OnboardingStep.notification) {
      _finish();
    } else {
      _go(1);
    }
  }

  void _skip() {
    ref.read(onboardingProvider.notifier).resetStep(_step);
    _next();
  }

  Future<void> _finish() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(onboardingProvider.notifier);
    var done = false;
    try {
      final draft = ref.read(onboardingProvider);
      await controller.finish(
        planName: draft.personalize
            ? l10n.presetName(draft.chosenPreset)
            : recommendedPlanName(l10n, draft.recommendation),
      );
      done = true;
    } on Object catch (e, s) {
      logError('setup.finish', e, s);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (done) {
      context.go(AppRoutes.today);
    } else {
      showSnack(messenger, l10n.onboardingSaveFailed);
    }
  }

  Future<void> _skipAll() async {
    await ref.read(onboardingProvider.notifier).skipAll();
    if (mounted) context.go(AppRoutes.today);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Keep the answers while the steps change.
    ref.watch(onboardingProvider);
    final step = switch (_step) {
      OnboardingStep.welcome => WelcomeStep(onNext: _next, onSkipAll: _skipAll),
      OnboardingStep.memorized => MemorizedStep(onNext: _next),
      OnboardingStep.strength => StrengthStep(onNext: _next),
      OnboardingStep.newMemorization => NewStep(onNext: _next),
      OnboardingStep.recommended => RecommendedStep(
        onUse: () {
          ref.read(onboardingProvider.notifier).useRecommended();
          _next();
        },
        onPersonalize: () {
          ref.read(onboardingProvider.notifier).personalize();
          _next();
        },
      ),
      OnboardingStep.preset => PresetStep(onNext: _next),
      OnboardingStep.restDays => RestDaysStep(onNext: _next),
      OnboardingStep.notification => NotificationStep(
        onFinish: _finish,
        busy: _busy,
      ),
    };

    return PopScope(
      canPop: _step == OnboardingStep.welcome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(-1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_step != OnboardingStep.welcome)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(8, 12, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => _go(-1),
                        tooltip: l10n.onboardingBack,
                        icon: const DirectionalChevron(
                          direction: ChevronDirection.back,
                          size: 24,
                        ),
                      ),
                      StepDots(
                        step: _flow.indexOf(_step),
                        total: _flow.length - 1,
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _busy ? null : _skip,
                        child: Text(l10n.onboardingSkip),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: KeyedSubtree(key: ValueKey(_step), child: step),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
