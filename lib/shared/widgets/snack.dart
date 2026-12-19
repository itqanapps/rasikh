import 'package:material_ui/material_ui.dart';

/// How long a plain snack bar stays on screen.
const snackDuration = Duration(seconds: 4);

/// How long a snack bar with an action (such as Undo) stays on screen.
const snackActionDuration = Duration(seconds: 6);

/// Shows [message] in a snack bar that dismisses itself, replacing the one
/// on screen. With [actionLabel] and [onAction] it carries an action button
/// and stays a little longer.
///
/// When the platform's accessible navigation is on (a screen reader), action
/// snack bars stay until dismissed so the action can be reached.
void showSnack(
  ScaffoldMessengerState messenger,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final hasAction = actionLabel != null && onAction != null;
  final accessible =
      MediaQuery.maybeAccessibleNavigationOf(messenger.context) ?? false;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        action: hasAction
            ? SnackBarAction(label: actionLabel, onPressed: onAction)
            : null,
        persist: hasAction && accessible,
        duration: duration ?? (hasAction ? snackActionDuration : snackDuration),
      ),
    );
}
