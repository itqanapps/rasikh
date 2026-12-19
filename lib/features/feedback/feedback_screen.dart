import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../data/ids.dart';
import '../../l10n/app_localizations.dart';
import '../../services/diagnostics/device_info.dart';
import '../../services/diagnostics/error_log.dart';
import '../../services/feedback/feedback_report.dart';
import '../../services/feedback/feedback_sender.dart';
import '../../shared/format/formatters.dart';
import '../../shared/widgets/bottom_inset.dart';
import '../../shared/widgets/list_card.dart';
import '../../shared/widgets/segmented_control.dart';
import '../../shared/widgets/snack.dart';

/// Opens the problem report and feedback page.
void openFeedback(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const FeedbackScreen()));

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

/// Lets the user write a problem report or suggestion, optionally with the
/// error log, see exactly what will be sent, and send it. Nothing leaves
/// the device before Send is tapped.
class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _id = newId();
  final _createdAt = DateTime.now();
  final _message = TextEditingController();
  final _email = TextEditingController();
  var _kind = FeedbackKind.bug;
  var _includeLog = false;
  var _sending = false;
  List<ErrorLogEntry> _log = const [];
  var _pending = 0;

  @override
  void initState() {
    super.initState();
    _message.addListener(_changed);
    _email.addListener(_changed);
    _load();
  }

  Future<void> _load() async {
    final log = await ref.read(errorLogProvider).entries();
    final pending = await ref.read(feedbackSenderProvider).pendingCount();
    if (!mounted) return;
    setState(() {
      _log = log;
      _pending = pending;
    });
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _message.dispose();
    _email.dispose();
    super.dispose();
  }

  String get _emailText => _email.text.trim();

  bool get _emailValid =>
      _emailText.isEmpty || _emailPattern.hasMatch(_emailText);

  bool get _canSend =>
      !_sending && _message.text.trim().isNotEmpty && _emailValid;

  FeedbackReport _report() {
    final device = ref.read(deviceInfoProvider);
    return FeedbackReport(
      id: _id,
      kind: _kind,
      message: _message.text.trim(),
      email: _emailText.isEmpty ? null : _emailText,
      createdAt: _createdAt,
      appVersion: appRelease,
      locale: AppLocalizations.of(context).localeName,
      os: device.os,
      model: device.model,
      log: _includeLog && _log.isNotEmpty ? _log : null,
    );
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    final outcome = await ref.read(feedbackSenderProvider).send(_report());
    if (!mounted) return;
    setState(() => _sending = false);
    final text = switch (outcome) {
      SendOutcome.sent => l10n.feedbackSent,
      SendOutcome.queued => l10n.feedbackQueued,
      SendOutcome.rateLimited => l10n.feedbackRateLimited,
    };
    showSnack(messenger, text);
    if (outcome != SendOutcome.rateLimited) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final theme = Theme.of(context);
    final muted = TextStyle(fontSize: 13, color: c.muted, height: 1.6);
    final hasLog = _log.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: ListView(
        padding: withBottomInset(
          context,
          const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 32),
        ),
        children: [
          Text(l10n.feedbackIntro, style: muted),
          const SizedBox(height: AppSpacing.lg),
          ListHeading(l10n.feedbackKind),
          SegmentedControl<FeedbackKind>(
            segments: [
              Segment(FeedbackKind.bug, l10n.feedbackKindBug),
              Segment(FeedbackKind.suggestion, l10n.feedbackKindSuggestion),
              Segment(FeedbackKind.other, l10n.feedbackKindOther),
            ],
            selected: _kind,
            onChanged: (kind) => setState(() => _kind = kind),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            controller: _message,
            minLines: 5,
            maxLines: 10,
            maxLength: 4000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.feedbackMessage,
              hintText: l10n.feedbackMessageHint,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: l10n.feedbackEmail,
              errorText: _emailValid ? null : l10n.feedbackEmailInvalid,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ListCard(
            children: [
              ListRow(
                title: l10n.feedbackIncludeLog,
                subtitle: hasLog
                    ? l10n.feedbackLogCount(ref.number(_log.length))
                    : l10n.feedbackLogEmpty,
                chevron: false,
                onTap: hasLog
                    ? () => setState(() => _includeLog = !_includeLog)
                    : null,
                trailing: Switch(
                  value: _includeLog && hasLog,
                  onChanged: hasLog
                      ? (v) => setState(() => _includeLog = v)
                      : null,
                ),
              ),
            ],
          ),
          ListNote(l10n.feedbackLogHint),
          const SizedBox(height: AppSpacing.md),
          ListCard(
            children: [
              Theme(
                data: theme.copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    l10n.feedbackPreview,
                    style: TextStyle(fontSize: 15, color: c.ink),
                  ),
                  childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                    14,
                    0,
                    14,
                    14,
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: SelectableText(
                        feedbackPreview(_report()),
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontFamilyFallback: const [AppFonts.ui],
                          fontSize: 11,
                          height: 1.4,
                          color: c.inkSoft,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_pending > 0)
            ListNote(l10n.feedbackPending(ref.number(_pending))),
          const SizedBox(height: AppSpacing.xl),
          FilledButton(
            onPressed: _canSend ? _send : null,
            style: FilledButton.styleFrom(minimumSize: const Size(64, 50)),
            child: Text(l10n.feedbackSend),
          ),
        ],
      ),
    );
  }
}
