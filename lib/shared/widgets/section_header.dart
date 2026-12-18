import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// Section title with an optional short subtitle and an optional (i) button
/// that shows or hides an explanation bubble below the header.
class SectionHeader extends StatefulWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.info,
  });

  final String title;
  final String? subtitle;

  /// Explanation shown when the (i) button is toggled on. No button if null.
  final String? info;

  @override
  State<SectionHeader> createState() => _SectionHeaderState();
}

class _SectionHeaderState extends State<SectionHeader> {
  bool _showInfo = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final info = widget.info;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (widget.subtitle != null)
                    Text(
                      widget.subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (info != null)
              IconButton(
                onPressed: () => setState(() => _showInfo = !_showInfo),
                isSelected: _showInfo,
                tooltip: AppLocalizations.of(context).infoButtonTooltip,
                icon: const Icon(Icons.info_outline, size: 20),
                selectedIcon: const Icon(Icons.info, size: 20),
                color: scheme.onSurfaceVariant,
              ),
          ],
        ),
        if (info != null && _showInfo)
          Container(
            margin: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: scheme.inverseSurface,
              borderRadius: BorderRadius.circular(AppRadii.button),
            ),
            child: Text(
              info,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onInverseSurface,
                height: 1.6,
              ),
            ),
          ),
      ],
    );
  }
}
