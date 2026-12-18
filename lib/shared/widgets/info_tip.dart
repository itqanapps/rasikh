import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';

/// The dark explanation bubble shown by an (i) button.
class InfoBubble extends StatelessWidget {
  const InfoBubble(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.inverseSurface,
        borderRadius: BorderRadius.circular(AppRadii.button),
      ),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onInverseSurface,
          height: 1.6,
        ),
      ),
    );
  }
}

/// [child] with an (i) button at its end that shows or hides an
/// explanation bubble below it.
class InfoTip extends StatefulWidget {
  const InfoTip({super.key, required this.text, required this.child});

  /// The explanation.
  final String text;

  /// What the tip explains, e.g. a header; it takes the remaining width.
  final Widget child;

  @override
  State<InfoTip> createState() => _InfoTipState();
}

class _InfoTipState extends State<InfoTip> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: widget.child),
            IconButton(
              onPressed: () => setState(() => _open = !_open),
              isSelected: _open,
              tooltip: AppLocalizations.of(context).infoButtonTooltip,
              icon: const Icon(Icons.info_outline, size: 20),
              selectedIcon: const Icon(Icons.info, size: 20),
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        if (_open) InfoBubble(widget.text),
      ],
    );
  }
}
