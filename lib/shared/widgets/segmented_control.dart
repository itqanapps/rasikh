import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';

/// One option of a [SegmentedControl].
class Segment<T> {
  const Segment(this.value, this.label);

  final T value;
  final String label;
}

/// A pill-shaped switch between a few equal options, e.g. «بالآيات» /
/// «بالصفحات».
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.dense = false,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Smaller text and height, for use inside a list row.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    final track = light ? Color.lerp(c.background, c.line, 0.6)! : c.background;
    final thumb = light ? c.surface : c.line;
    final text = Theme.of(context).textTheme.bodyMedium!;

    final pad = dense ? 3.0 : 4.0;
    // Dense controls get transparent space above and below so every
    // segment's tap area is at least 48 high.
    final extra = dense ? 4.0 : 0.0;

    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: extra),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: track,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: pad),
          child: Row(
            children: [
              for (final segment in segments)
                Expanded(
                  child: _segment(segment, extra + pad, thumb, text, c, light),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _segment(
    Segment<T> segment,
    double vertical,
    Color thumb,
    TextStyle text,
    AppColors c,
    bool light,
  ) {
    final isSelected = segment.value == selected;
    return Semantics(
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(segment.value),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: vertical),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            constraints: BoxConstraints(minHeight: dense ? 34 : 40),
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: dense ? 4 : 8),
            decoration: BoxDecoration(
              color: isSelected ? thumb : null,
              borderRadius: BorderRadius.circular(9),
              boxShadow: isSelected && light
                  ? const [
                      BoxShadow(
                        color: Color(0x1A14181F),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            // Long labels and large text sizes shrink instead of breaking
            // inside a word.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                segment.label,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
                style: text.copyWith(
                  fontSize: dense ? 12 : 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? c.ink : c.muted,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
