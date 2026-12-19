import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import 'directional_chevron.dart';
import 'segmented_control.dart';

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
    // Long values get at most a share of a narrow row, so the title keeps
    // room for its words; they wrap instead.
    Widget valueText(double rowWidth) => ConstrainedBox(
      constraints: BoxConstraints(maxWidth: math.min(180, rowWidth * 0.45)),
      child: Text(
        value!,
        style: TextStyle(fontSize: 14, color: c.muted),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
    Widget end(double rowWidth) =>
        trailing ??
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (value != null) valueText(rowWidth),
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
            horizontal: _rowPadding,
            vertical: 8,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(
                  child: _RowText(
                    title: title,
                    subtitle: subtitle,
                    titleColor: titleColor,
                    titleWidget: titleWidget,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                end(constraints.maxWidth),
              ],
            ),
          ),
        ),
      ),
    );
    // A switch row reads as one control: its title labels the switch.
    return trailing is Switch ? MergeSemantics(child: row) : row;
  }
}

/// Horizontal padding inside a [ListRow].
const _rowPadding = 14.0;

TextStyle _titleStyle(AppColors c, Color? color) => TextStyle(
  fontSize: 15,
  color: color ?? c.ink,
  fontWeight: color == null ? null : FontWeight.w600,
);

TextStyle _subtitleStyle(AppColors c) =>
    TextStyle(fontSize: 12, color: c.muted, height: 1.5);

/// The title and optional subtitle of a row.
class _RowText extends StatelessWidget {
  const _RowText({
    required this.title,
    this.subtitle,
    this.titleColor,
    this.titleWidget,
  });

  final String title;
  final String? subtitle;
  final Color? titleColor;
  final Widget? titleWidget;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        titleWidget ?? Text(title, style: _titleStyle(c, titleColor)),
        if (subtitle != null) Text(subtitle!, style: _subtitleStyle(c)),
      ],
    );
  }
}

/// A [ListRow] whose control is a dense [SegmentedControl].
///
/// The segments sit at the end of the row, [width] wide, when the title
/// fits beside them. Otherwise they narrow down to the width their labels
/// need, and when even that leaves too little room for the title they move
/// to their own full-width line below it. Either way the title never
/// breaks inside a word and the labels keep their size where possible.
class SegmentedRow<T> extends StatelessWidget {
  const SegmentedRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.width,
    required this.segments,
    required this.selected,
    required this.onChanged,
    this.action,
  });

  final String title;
  final String? subtitle;

  /// Preferred width of the segments when they share the line with the
  /// title.
  final double width;
  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  /// A button after the segments, e.g. remove. Stays beside the title when
  /// the segments move below it.
  final Widget? action;

  /// Room a wrapping subtitle needs beside the segments, before text scale.
  static const _subtitleMinWidth = 120.0;

  /// Width of an icon button [action].
  static const _actionWidth = 48.0;

  double _textWidth(BuildContext context, String text, TextStyle style) {
    var effective = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: effective),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget control() => SegmentedControl<T>(
      dense: true,
      segments: segments,
      selected: selected,
      onChanged: onChanged,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - 2 * _rowPadding;
        final actionWidth = action == null ? 0.0 : _actionWidth;
        final natural = SegmentedControl.naturalWidth(
          context,
          segments,
          dense: true,
        );
        // A few pixels of slack keep rounding from wrapping the title.
        var textWidth = _textWidth(context, title, _titleStyle(c, null)) + 4;
        if (subtitle != null) {
          final scaler = MediaQuery.textScalerOf(context);
          textWidth = math.max(
            textWidth,
            math.min(
              _textWidth(context, subtitle!, _subtitleStyle(c)),
              scaler.scale(_subtitleMinWidth),
            ),
          );
        }
        final room = available - textWidth - AppSpacing.sm - actionWidth;

        if (room >= natural) {
          return ListRow(
            title: title,
            subtitle: subtitle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: math.min(math.max(width, natural), room),
                  child: control(),
                ),
                ?action,
              ],
            ),
          );
        }

        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              _rowPadding,
              10,
              _rowPadding,
              6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _RowText(title: title, subtitle: subtitle),
                    ),
                    ?action,
                  ],
                ),
                const SizedBox(height: 2),
                control(),
              ],
            ),
          ),
        );
      },
    );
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
