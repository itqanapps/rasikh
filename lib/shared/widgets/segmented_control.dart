import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';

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
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    final track = light ? Color.lerp(c.background, c.line, 0.6)! : c.background;
    final thumb = light ? c.surface : c.line;
    final text = Theme.of(context).textTheme.bodyMedium!;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final segment in segments)
            Expanded(
              child: Semantics(
                selected: segment.value == selected,
                inMutuallyExclusiveGroup: true,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(segment.value),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    constraints: const BoxConstraints(minHeight: 40),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: segment.value == selected ? thumb : null,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: segment.value == selected && light
                          ? const [
                              BoxShadow(
                                color: Color(0x1A14181F),
                                blurRadius: 3,
                                offset: Offset(0, 1),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      segment.label,
                      textAlign: TextAlign.center,
                      style: text.copyWith(
                        fontSize: 14,
                        fontWeight: segment.value == selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: segment.value == selected ? c.ink : c.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
