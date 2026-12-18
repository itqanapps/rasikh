import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/theme.dart';
import '../../l10n/app_localizations.dart';
import '../format/formatters.dart';

/// A labelled number with + and − buttons, e.g. «من آية ١٣».
///
/// Holding a button repeats it; tapping the number lets the user type it.
class NumberStepper extends ConsumerWidget {
  const NumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  void _set(int v) {
    final clamped = v.clamp(min, max);
    if (clamped != value) onChanged(clamped);
  }

  Future<void> _type(BuildContext context) async {
    final typed = await showDialog<int>(
      context: context,
      builder: (_) => _NumberDialog(label: label, value: value),
    );
    if (typed != null) _set(typed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StepButton(
                icon: Icons.add,
                tooltip: l10n.stepperIncrease,
                onStep: value < max ? () => _set(value + 1) : null,
              ),
              Expanded(
                child: Semantics(
                  label: label,
                  value: ref.number(value),
                  button: true,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => _type(context),
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        ref.number(value),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.remove,
                tooltip: l10n.stepperDecrease,
                onStep: value > min ? () => _set(value - 1) : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A square step button that repeats while held.
class _StepButton extends StatefulWidget {
  const _StepButton({
    required this.icon,
    required this.tooltip,
    required this.onStep,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onStep;

  @override
  State<_StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<_StepButton> {
  Timer? _timer;

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final enabled = widget.onStep != null;
    return GestureDetector(
      onLongPressStart: enabled
          ? (_) => _timer = Timer.periodic(
              const Duration(milliseconds: 70),
              (_) => widget.onStep?.call(),
            )
          : null,
      onLongPressEnd: (_) => _stop(),
      onLongPressCancel: _stop,
      child: SizedBox.square(
        dimension: 44,
        child: OutlinedButton(
          onPressed: widget.onStep,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size.square(44),
          ),
          child: Icon(
            widget.icon,
            size: 20,
            semanticLabel: widget.tooltip,
            color: enabled ? c.ink : c.line,
          ),
        ),
      ),
    );
  }
}

class _NumberDialog extends StatefulWidget {
  const _NumberDialog({required this.label, required this.value});

  final String label;
  final int value;

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _controller = TextEditingController(text: '${widget.value}');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() =>
      Navigator.pop(context, int.tryParse(_controller.text.trim()));

  @override
  Widget build(BuildContext context) {
    final m = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.label),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(m.cancelButtonLabel),
        ),
        TextButton(onPressed: _submit, child: Text(m.okButtonLabel)),
      ],
    );
  }
}
