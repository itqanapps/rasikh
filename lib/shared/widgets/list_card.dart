import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import 'directional_chevron.dart';

/// A rounded card holding rows separated by thin lines, as in the settings
/// and plan screens.
class ListCard extends StatelessWidget {
  const ListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.cardSmall),
        side: BorderSide(color: c.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.line),
            child,
          ],
        ],
      ),
    );
  }
}

/// A row of a [ListCard]: title with an optional subtitle, and at the end a
/// value with a forward chevron (when tappable) or a custom [trailing].
class ListRow extends StatelessWidget {
  const ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.trailing,
    this.onTap,
    this.chevron = true,
    this.titleColor,
    this.titleWidget,
  });

  final String title;
  final String? subtitle;

  /// Current value shown before the chevron, e.g. «العربية».
  final String? value;
  final Widget? leading;

  /// Replaces the value and chevron, e.g. a switch.
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Whether a tappable row shows a forward chevron.
  final bool chevron;
  final Color? titleColor;

  /// Replaces the title text, e.g. for Quranic text.
  final Widget? titleWidget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final end =
        trailing ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  value!,
                  style: TextStyle(fontSize: 14, color: c.muted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (onTap != null && chevron) ...[
              const SizedBox(width: AppSpacing.xs),
              DirectionalChevron(color: c.muted, size: 18),
            ],
          ],
        );
    final row = InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    titleWidget ??
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 15,
                            color: titleColor ?? c.ink,
                            fontWeight: titleColor == null
                                ? null
                                : FontWeight.w600,
                          ),
                        ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 12,
                          color: c.muted,
                          height: 1.5,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              end,
            ],
          ),
        ),
      ),
    );
    // A switch row reads as one control: its title labels the switch.
    return trailing is Switch ? MergeSemantics(child: row) : row;
  }
}

/// A small muted heading above a [ListCard], e.g. «العرض».
class ListHeading extends StatelessWidget {
  const ListHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: context.colors.muted,
        ),
      ),
    );
  }
}

/// A short muted note below a [ListCard].
class ListNote extends StatelessWidget {
  const ListNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, end: 4, top: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: context.colors.muted,
          height: 1.6,
        ),
      ),
    );
  }
}
