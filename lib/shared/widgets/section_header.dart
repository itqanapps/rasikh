import 'package:material_ui/material_ui.dart';

import 'info_tip.dart';

/// Section title with an optional short subtitle and an optional (i) button
/// that shows or hides an explanation bubble below the header.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.info,
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// Explanation shown when the (i) button is toggled on. No button if null.
  final String? info;

  /// Optional widget at the end of the title row, e.g. a count.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
    final info = this.info;
    return info == null ? header : InfoTip(text: info, child: header);
  }
}
