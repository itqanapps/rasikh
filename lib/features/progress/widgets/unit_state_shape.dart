import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import 'map_style.dart';

/// Paints a map cell or legend swatch for a unit state, with cues that do
/// not rely on color alone:
/// - partial: the not-started fill with its start half (split along the
///   diagonal, mirrored in RTL) in the partial fill and a thin edge line;
///   [edgeGap] keeps the line clear of a centered label;
/// - due: an inner ring and a dot in the top end corner;
/// - other states: a solid fill.
class UnitStatePainter extends CustomPainter {
  const UnitStatePainter({
    required this.state,
    required this.colors,
    required this.textDirection,
    required this.radius,
    this.ringWidth = 2,
    this.markRadius = 2.5,
    this.edgeWidth = 1,
    this.edgeGap = 0,
  });

  final UnitState state;
  final AppColors colors;
  final TextDirection textDirection;
  final double radius;
  final double ringWidth;
  final double markRadius;
  final double edgeWidth;

  /// Half the height of the middle band the partial edge line skips.
  final double edgeGap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final fill = unitStateColor(colors, state);
    final rtl = textDirection == TextDirection.rtl;
    final startX = rtl ? size.width : 0.0;
    final endX = rtl ? 0.0 : size.width;

    canvas.save();
    canvas.clipRRect(shape);
    if (state == UnitState.partial) {
      canvas.drawRect(rect, Paint()..color = colors.mapNotStarted);
      final half = Path()
        ..moveTo(startX, 0)
        ..lineTo(startX, size.height)
        ..lineTo(endX, size.height)
        ..close();
      canvas.drawPath(half, Paint()..color = fill);
      // The edge line stops short of the middle, where the number sits.
      final edge = Paint()
        ..color = partialEdgeColor(colors)
        ..strokeWidth = edgeWidth;
      Offset at(double y) =>
          Offset(startX + (endX - startX) * y / size.height, y);
      final gap = edgeGap.clamp(0.0, size.height / 2);
      canvas.drawLine(at(0), at(size.height / 2 - gap), edge);
      canvas.drawLine(at(size.height / 2 + gap), at(size.height), edge);
    } else {
      canvas.drawRect(rect, Paint()..color = fill);
    }
    if (state == UnitState.due) {
      final ring = dueRingColor(fill);
      canvas.drawRRect(
        shape.deflate(ringWidth / 2),
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth,
      );
      final inset = ringWidth + markRadius + 1.5;
      canvas.drawCircle(
        Offset(rtl ? inset : size.width - inset, inset),
        markRadius,
        Paint()..color = ring,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(UnitStatePainter old) =>
      old.state != state ||
      old.colors != colors ||
      old.textDirection != textDirection ||
      old.radius != radius ||
      old.ringWidth != ringWidth ||
      old.markRadius != markRadius ||
      old.edgeWidth != edgeWidth ||
      old.edgeGap != edgeGap;
}

/// A small square showing a unit state the way map cells do, for legends.
class StateSwatch extends StatelessWidget {
  const StateSwatch({super.key, required this.state, this.size = 14});

  final UnitState state;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: UnitStatePainter(
      state: state,
      colors: context.colors,
      textDirection: Directionality.of(context),
      radius: size * 0.25,
      ringWidth: 1.5,
      markRadius: size * 0.12,
      edgeWidth: 0.75,
    ),
  );
}
