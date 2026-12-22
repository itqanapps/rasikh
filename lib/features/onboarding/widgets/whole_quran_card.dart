import 'package:material_ui/material_ui.dart';

import '../../../app/theme/theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// A card that selects the whole Quran at once, shown above the juz and
/// surah pickers. It shows as selected whenever the selection covers the
/// whole Quran, however it was made.
class WholeQuranCard extends StatelessWidget {
  const WholeQuranCard({
    super.key,
    required this.selected,
    required this.onToggle,
  });

  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    return Semantics(
      checked: selected,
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
          onTap: onToggle,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? c.primary : c.separator,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.importWholeTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.importWholeHint,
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
          ),
        ),
      ),
    );
  }
}
