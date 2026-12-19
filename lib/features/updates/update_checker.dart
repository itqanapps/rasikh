import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/updates/update_controller.dart';
import 'update_sheet.dart';

/// Checks quietly for a new version once the main screens are shown (never
/// during setup) and prompts if one is found. The controller limits checks
/// to one a day.
class UpdateChecker extends ConsumerStatefulWidget {
  const UpdateChecker({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<UpdateChecker> createState() => _UpdateCheckerState();
}

class _UpdateCheckerState extends ConsumerState<UpdateChecker> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final info = await ref.read(updateControllerProvider).autoCheck();
    if (info != null && mounted) await showUpdateSheet(context, info);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
