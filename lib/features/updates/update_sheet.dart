import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../services/updates/update_controller.dart';
import '../../services/updates/update_source.dart';
import '../../shared/widgets/app_sheet.dart';

/// The update prompt: version, release notes and four answers (update now,
/// remind me later, skip this version, don't ask again).
Future<void> showUpdateSheet(BuildContext context, UpdateInfo info) =>
    showAppSheet<void>(context, builder: (_) => UpdateSheet(info: info));

class UpdateSheet extends ConsumerWidget {
  const UpdateSheet({super.key, required this.info});

  final UpdateInfo info;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final controller = ref.read(updateControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    Future<void> answer(Future<void> Function() action, [String? note]) async {
      navigator.pop();
      await action();
      if (note != null) {
        messenger.showSnackBar(SnackBar(content: Text(note)));
      }
    }

    Future<void> update() async {
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l10n.updateStarting)));
      final failure = await controller.startUpdate();
      if (failure != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(updateFailureText(l10n, failure.kind)),
              duration: const Duration(seconds: 8),
            ),
          );
      }
    }

    final notes = info.notes;
    return SheetScaffold(
      title: l10n.updateSheetTitle,
      subtitle: Text(l10n.aboutVersion(info.version)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (notes != null) ...[
            Text(
              l10n.updateSheetNotes,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: c.muted,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: SingleChildScrollView(
                child: Text(
                  notes,
                  style: TextStyle(fontSize: 14, color: c.inkSoft, height: 1.6),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          FilledButton(
            onPressed: update,
            style: FilledButton.styleFrom(minimumSize: const Size(64, 50)),
            child: Text(l10n.updateNow),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => answer(controller.remindLater),
            style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
            child: Text(l10n.updateLater),
          ),
          TextButton(
            onPressed: () => answer(() => controller.skip(info)),
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            child: Text(l10n.updateSkip),
          ),
          TextButton(
            onPressed: () => answer(
              () => controller.setPrompts(false),
              l10n.updateNeverDone,
            ),
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            child: Text(l10n.updateNever),
          ),
        ],
      ),
    );
  }
}

/// A calm message for a failed update, by [kind].
String updateFailureText(AppLocalizations l10n, UpdateFailureKind kind) =>
    switch (kind) {
      UpdateFailureKind.download => l10n.updateDownloadFailed,
      UpdateFailureKind.install => l10n.updateInstallFailed,
      UpdateFailureKind.cancelled => l10n.updateCancelled,
      UpdateFailureKind.signIn => l10n.updatesSignInNeeded,
      UpdateFailureKind.notAvailable => l10n.updatesUpToDate,
      UpdateFailureKind.other => l10n.updateStartFailed,
    };
