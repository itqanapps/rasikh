import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';

/// The Rasikh mark: a rounded teal tile with a stem, a leaf, the ground
/// line and three roots ("firmly rooted").
class AppMark extends StatelessWidget {
  const AppMark({super.key, this.size = 72, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      excludeSemantics: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _MarkPainter(context.colors.primary),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 48x48 grid.
    final s = size.width / 48;
    canvas.scale(s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 48, 48),
        const Radius.circular(13),
      ),
      Paint()..color = color,
    );
    final stroke = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawLine(const Offset(24, 30), const Offset(24, 14), stroke)
      ..drawPath(
        Path()
          ..moveTo(24, 19)
          ..cubicTo(24, 15, 27, 12.5, 31, 12)
          ..cubicTo(30.7, 16, 28, 18.5, 24, 19)
          ..close(),
        stroke,
      )
      ..drawLine(const Offset(13, 30), const Offset(35, 30), stroke)
      ..drawLine(const Offset(24, 30), const Offset(19, 37), stroke)
      ..drawLine(const Offset(24, 30), const Offset(24, 38), stroke)
      ..drawLine(const Offset(24, 30), const Offset(29, 37), stroke);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => oldDelegate.color != color;
}
