import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';

/// A selectable card with a title and an optional description, used for
/// single choices (radio style when [radio] is true).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    this.description,
    required this.selected,
    required this.onTap,
    this.radio = false,
    this.footer,
  });

  final String title;
  final String? description;
  final bool selected;
  final VoidCallback onTap;

  /// Shows a radio dot before the text.
  final bool radio;

  /// Extra content shown under the text, e.g. a preview when selected.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final theme = Theme.of(context);
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? c.primarySoft : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.cardSmall),
          side: BorderSide(
            color: selected ? c.primary : c.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (radio) ...[
                      _RadioDot(selected: selected),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (description != null)
                            Text(
                              description!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                                color: c.muted,
                                height: 1.6,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.surface,
        border: Border.all(
          color: selected ? c.primary : c.separator,
          width: selected ? 7 : 2,
        ),
      ),
    );
  }
}
