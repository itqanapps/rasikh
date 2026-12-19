import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import 'bottom_inset.dart';

/// Shows a modal bottom sheet in the app style; [builder] usually returns a
/// [SheetScaffold].
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // Above the bottom navigation bar, like a full-screen sheet.
  useRootNavigator: true,
  builder: builder,
);

/// Layout of a bottom sheet: drag handle, title, optional subtitle, body and
/// a row of actions. Scrolls when the content is taller than the screen. The
/// sheet's background reaches the bottom edge, while its content stays above
/// the system navigation bar and the keyboard.
class SheetScaffold extends StatelessWidget {
  const SheetScaffold({
    super.key,
    this.title = '',
    this.titleWidget,
    this.subtitle,
    this.body,
    this.actions = const [],
  });

  final String title;

  /// Replaces the [title] text, e.g. a title row with a status chip.
  final Widget? titleWidget;

  /// Short text (or rich text) below the title.
  final Widget? subtitle;
  final Widget? body;

  /// Buttons at the bottom; the first one usually takes the free width.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: withBottomInset(
          context,
          const EdgeInsetsDirectional.fromSTEB(20, 10, 20, 24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            titleWidget ??
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.xs),
              DefaultTextStyle.merge(
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.7,
                ),
                child: subtitle!,
              ),
            ],
            if (body != null) ...[const SizedBox(height: AppSpacing.lg), body!],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(child: actions.first),
                  for (final action in actions.skip(1)) ...[
                    const SizedBox(width: AppSpacing.sm),
                    action,
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
