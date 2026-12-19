import 'package:material_ui/material_ui.dart';

/// [padding] with the bottom system inset (gesture bar or the three-button
/// navigation bar) added, for scrolling content that reaches the bottom edge
/// of the screen. Inside the home shell the navigation bar already takes the
/// inset, so this adds nothing there.
EdgeInsetsDirectional withBottomInset(
  BuildContext context,
  EdgeInsetsDirectional padding,
) => padding.copyWith(
  bottom: padding.bottom + MediaQuery.paddingOf(context).bottom,
);
