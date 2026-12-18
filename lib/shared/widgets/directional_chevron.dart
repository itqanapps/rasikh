import 'package:material_ui/material_ui.dart';

/// Logical direction of a chevron.
enum ChevronDirection {
  /// Toward the end side: disclosure, "next", "open".
  forward,

  /// Toward the start side: "back", "previous".
  back,
}

/// A chevron that points according to the ambient text direction.
///
/// [ChevronDirection.forward] points to the end side (left in RTL, right in
/// LTR); [ChevronDirection.back] points the opposite way. The shape is
/// painted, never a text glyph like ‹ ›, which bidi mirroring would flip.
class DirectionalChevron extends StatelessWidget {
  const DirectionalChevron({
    super.key,
    this.direction = ChevronDirection.forward,
    this.size = 20,
    this.color,
    this.semanticLabel,
  });

  final ChevronDirection direction;
  final double size;

  /// Defaults to the ambient icon color.
  final Color? color;
  final String? semanticLabel;

  /// Whether a chevron in [direction] points left under [textDirection].
  static bool pointsLeft(
    ChevronDirection direction,
    TextDirection textDirection,
  ) {
    final rtl = textDirection == TextDirection.rtl;
    return direction == ChevronDirection.forward ? rtl : !rtl;
  }

  @override
  Widget build(BuildContext context) {
    final left = pointsLeft(direction, Directionality.of(context));
    final paint = CustomPaint(
      size: Size.square(size),
      painter: ChevronPainter(
        pointsLeft: left,
        color: color ?? IconTheme.of(context).color ?? const Color(0xFF000000),
      ),
    );
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel == null,
      child: paint,
    );
  }
}

/// Paints a stroked chevron pointing left or right.
@visibleForTesting
class ChevronPainter extends CustomPainter {
  const ChevronPainter({required this.pointsLeft, required this.color});

  final bool pointsLeft;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final tipX = pointsLeft ? w * 0.36 : w * 0.64;
    final tailX = pointsLeft ? w * 0.60 : w * 0.40;
    final path = Path()
      ..moveTo(tailX, h * 0.25)
      ..lineTo(tipX, h * 0.5)
      ..lineTo(tailX, h * 0.75);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = w / 12
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(ChevronPainter oldDelegate) =>
      oldDelegate.pointsLeft != pointsLeft || oldDelegate.color != color;
}
