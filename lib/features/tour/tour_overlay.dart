import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/format/formatters.dart';
import 'tour_controller.dart';

/// Shows the app tour over [child] (the home shell): a dimmed screen with
/// a cut-out around the highlighted part and a card with Next and Skip.
/// Starts by itself once, after setup, unless it was seen before.
class TourOverlay extends ConsumerStatefulWidget {
  const TourOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<TourOverlay> createState() => _TourOverlayState();
}

class _TourOverlayState extends ConsumerState<TourOverlay> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = ref.read(settingsProvider);
      if (s.onboardingDone && !s.tourSeen && ref.read(tourProvider) == null) {
        ref.read(tourProvider.notifier).start();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final step = ref.watch(tourProvider);
    return Stack(
      children: [
        widget.child,
        if (step != null)
          Positioned.fill(
            child: PopScope(
              canPop: false,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) ref.read(tourProvider.notifier).end();
              },
              child: _TourLayer(step: step),
            ),
          ),
      ],
    );
  }
}

class _TourLayer extends ConsumerStatefulWidget {
  const _TourLayer({required this.step});

  final int step;

  @override
  ConsumerState<_TourLayer> createState() => _TourLayerState();
}

class _TourLayerState extends ConsumerState<_TourLayer> {
  Rect? _hole;

  @override
  void initState() {
    super.initState();
    _measureAfterFrame();
  }

  @override
  void didUpdateWidget(_TourLayer old) {
    super.didUpdateWidget(old);
    if (old.step != widget.step) _measureAfterFrame();
  }

  /// Reads where the target is once it is laid out.
  void _measureAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final hole = _targetRect();
      if (hole != _hole) setState(() => _hole = hole);
    });
  }

  Rect? _targetRect() {
    final keys = ref.read(tourKeysProvider);
    Rect? of(GlobalKey key) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return null;
      final layer = context.findRenderObject() as RenderBox?;
      if (layer == null || !layer.hasSize) return null;
      final topLeft = layer.globalToLocal(box.localToGlobal(Offset.zero));
      return topLeft & box.size;
    }

    final target = tourSteps[widget.step];
    switch (target) {
      case TourTarget.task:
        return of(keys.task);
      case TourTarget.dayStrip:
        return of(keys.dayStrip);
      case TourTarget.progressTab || TourTarget.planTab || TourTarget.moreTab:
        final bar = of(keys.navBar);
        if (bar == null) return null;
        final index = switch (target) {
          TourTarget.progressTab => 1,
          TourTarget.planTab => 2,
          _ => 3,
        };
        final width = bar.width / 4;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final left = rtl
            ? bar.right - (index + 1) * width
            : bar.left + index * width;
        return Rect.fromLTWH(left, bar.top, width, bar.height);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final (title, body) = _texts(l10n, tourSteps[widget.step]);
    final last = widget.step == tourSteps.length - 1;
    final controller = ref.read(tourProvider.notifier);

    final card = Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
        side: BorderSide(color: c.line),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 16, 18, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tourStepOf(
                ref.number(widget.step + 1),
                ref.number(tourSteps.length),
              ),
              style: TextStyle(fontSize: 12, color: c.muted),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              style: TextStyle(fontSize: 14, height: 1.6, color: c.inkSoft),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (!last)
                  TextButton(
                    onPressed: controller.end,
                    style: TextButton.styleFrom(foregroundColor: c.muted),
                    child: Text(l10n.tourSkip),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: controller.next,
                  child: Text(last ? l10n.tourDone : l10n.tourNext),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        const margin = 20.0;
        // Keep the ring on screen (e.g. around the bottom tabs).
        final hole = _hole
            ?.inflate(6)
            .intersect((Offset.zero & size).deflate(2));
        final Widget placed;
        if (hole == null) {
          placed = SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(margin),
                child: card,
              ),
            ),
          );
        } else if (hole.center.dy > size.height / 2) {
          placed = Positioned(
            left: margin,
            right: margin,
            bottom: size.height - hole.top + 12,
            child: card,
          );
        } else {
          placed = Positioned(
            left: margin,
            right: margin,
            top: hole.bottom + 12,
            child: card,
          );
        }
        return Stack(
          children: [
            // Taps outside the card do nothing while the tour is open.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: CustomPaint(
                  painter: _ScrimPainter(
                    hole: hole,
                    scrim: Colors.black.withValues(
                      alpha: Theme.of(context).brightness == Brightness.dark
                          ? 0.72
                          : 0.62,
                    ),
                    ring: c.primary,
                  ),
                ),
              ),
            ),
            if (hole == null) Positioned.fill(child: placed) else placed,
          ],
        );
      },
    );
  }

  static (String, String) _texts(AppLocalizations l10n, TourTarget target) =>
      switch (target) {
        TourTarget.task => (l10n.tourTaskTitle, l10n.tourTaskBody),
        TourTarget.dayStrip => (l10n.tourDaysTitle, l10n.tourDaysBody),
        TourTarget.progressTab => (l10n.tabProgress, l10n.tourProgressBody),
        TourTarget.planTab => (l10n.tabPlan, l10n.tourPlanBody),
        TourTarget.moreTab => (l10n.tabMore, l10n.tourMoreBody),
      };
}

/// Dims everything except [hole], which gets a thin ring.
class _ScrimPainter extends CustomPainter {
  const _ScrimPainter({
    required this.hole,
    required this.scrim,
    required this.ring,
  });

  final Rect? hole;
  final Color scrim;
  final Color ring;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Path()..addRect(Offset.zero & size);
    final hole = this.hole;
    if (hole == null) {
      canvas.drawPath(screen, Paint()..color = scrim);
      return;
    }
    final cutout = RRect.fromRectAndRadius(hole, const Radius.circular(18));
    canvas.drawPath(
      Path.combine(PathOperation.difference, screen, Path()..addRRect(cutout)),
      Paint()..color = scrim,
    );
    canvas.drawRRect(
      cutout,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) =>
      old.hole != hole || old.scrim != scrim || old.ring != ring;
}
