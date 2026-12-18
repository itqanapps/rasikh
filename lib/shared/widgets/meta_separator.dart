import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';

/// Thin 1x12 vertical divider placed between metadata items, e.g.
/// «ص ٥٥٩–٥٦٢ | ٤ صفحات».
///
/// Use this instead of a "·" character, which reads as the Arabic-Indic
/// zero (٠) next to numbers.
class MetaSeparator extends StatelessWidget {
  const MetaSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: SizedBox(
        width: 1,
        height: 12,
        child: ColoredBox(color: context.colors.separator),
      ),
    );
  }
}
