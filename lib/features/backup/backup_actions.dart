import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../app/app_info.dart';
import '../../app/clock.dart';
import '../../data/export_import.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../services/diagnostics/log_error.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/app_sheet.dart';
import '../plan/plan_draft.dart';
import 'backup_files.dart';

/// Writes all data to a JSON file the user chooses.
Future<void> exportData(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final backup = await exportBackup(
      ref.read(databaseProvider),
      appVersion: appVersion,
    );
    final bytes = Uint8List.fromList(utf8.encode(encodeBackup(backup)));
    final name = 'rasikh-${ref.read(todayProvider).toIso()}.json';
    final saved = await ref.read(backupFilesProvider).save(name, bytes);
    if (saved) _notify(messenger, l10n.exportDone);
  } on Object catch (e, s) {
    logError('backup.export', e, s);
    _notify(messenger, l10n.exportFailed);
  }
}

/// Reads a JSON file the user picks and, after a confirmation, replaces all
/// data with it.
Future<void> importData(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final Uint8List? bytes;
  try {
    bytes = await ref.read(backupFilesProvider).open();
  } on Object catch (e, s) {
    logError('backup.open', e, s);
    _notify(messenger, l10n.importReadFailed);
    return;
  }
  if (bytes == null || !context.mounted) return;

  final Backup backup;
  try {
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      throw const ImportException(ImportErrorKind.notJson);
    }
    backup = decodeBackup(text);
  } on ImportException catch (e) {
    await _showError(context, e.kind);
    return;
  }
  if (!context.mounted) return;

  final confirmed = await showAppSheet<bool>(
    context,
    builder: (_) => _ConfirmImport(backup: backup),
  );
  if (confirmed != true) return;
  await importBackup(ref.read(databaseProvider), backup);
  ref.read(planDraftProvider.notifier).discard();
  _notify(messenger, l10n.importDone);
}

/// The message for an import error.
String importErrorMessage(AppLocalizations l10n, ImportErrorKind kind) =>
    switch (kind) {
      ImportErrorKind.notJson => l10n.importErrorNotJson,
      ImportErrorKind.notRasikh => l10n.importErrorNotRasikh,
      ImportErrorKind.unsupportedVersion => l10n.importErrorVersion,
      ImportErrorKind.invalidData => l10n.importErrorInvalid,
    };

Future<void> _showError(BuildContext context, ImportErrorKind kind) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<void>(
    context,
    builder: (context) => SheetScaffold(
      title: l10n.importErrorTitle,
      subtitle: Text(importErrorMessage(l10n, kind)),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
      ],
    ),
  );
}

class _ConfirmImport extends ConsumerWidget {
  const _ConfirmImport({required this.backup});

  final Backup backup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exported = backup.exportedAt.toLocal();
    final date = ref
        .dateFormatter(context)
        .full(LocalDate.fromDateTime(exported));
    return SheetScaffold(
      title: l10n.importConfirmTitle,
      subtitle: Text(
        l10n.importConfirmBody(
          date,
          l10n.entryCount(
            backup.events.length,
            ref.number(backup.events.length),
          ),
          l10n.planCount(backup.plans.length, ref.number(backup.plans.length)),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.importConfirmAction),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }
}

void _notify(ScaffoldMessengerState messenger, String message) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));
