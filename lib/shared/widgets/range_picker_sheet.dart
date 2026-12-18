import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../l10n/app_localizations.dart';
import 'app_sheet.dart';
import 'range_picker.dart';

/// Shows a [RangePicker] in a sheet with save and cancel; returns the picked
/// range, or null if cancelled.
Future<AyahRange?> showRangePickerSheet(
  BuildContext context, {
  required String title,
  Widget? subtitle,
  required AyahRange initial,
  AyahRange? suggested,
}) => showAppSheet<AyahRange>(
  context,
  builder: (context) => _RangePickerSheet(
    title: title,
    subtitle: subtitle,
    initial: initial,
    suggested: suggested,
  ),
);

class _RangePickerSheet extends StatefulWidget {
  const _RangePickerSheet({
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.suggested,
  });

  final String title;
  final Widget? subtitle;
  final AyahRange initial;
  final AyahRange? suggested;

  @override
  State<_RangePickerSheet> createState() => _RangePickerSheetState();
}

class _RangePickerSheetState extends State<_RangePickerSheet> {
  late AyahRange _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetScaffold(
      title: widget.title,
      subtitle: widget.subtitle,
      body: RangePicker(
        initial: widget.initial,
        suggested: widget.suggested,
        onChanged: (v) => _value = v,
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, _value),
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          child: Text(l10n.save),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}
