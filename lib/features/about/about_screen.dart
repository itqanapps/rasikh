import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_info.dart';
import '../../app/theme/theme.dart';
import '../../app/theme/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../services/updates/update_source.dart';
import '../../shared/widgets/app_mark.dart';
import '../../shared/widgets/bottom_inset.dart';
import '../../shared/widgets/list_card.dart';
import '../../shared/widgets/snack.dart';
import '../feedback/feedback_screen.dart';

/// Opens the about page.
void openAbout(BuildContext context) =>
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const AboutScreen()));

/// Adds the licenses of bundled assets (fonts) to the license page, next
/// to the package licenses Flutter collects.
void registerAssetLicenses() {
  const fonts = {
    'Noto Sans Arabic': 'noto_sans_arabic',
    'Noto Kufi Arabic': 'noto_kufi_arabic',
    'Amiri': 'amiri',
    'Inter': 'inter',
  };
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: dir) in fonts.entries) {
      final text = await rootBundle.loadString('assets/fonts/$dir/OFL.txt');
      yield LicenseEntryWithLineBreaks([name], text);
    }
    yield const LicenseEntryWithLineBreaks(['SQLite'], _sqliteNotice);
    yield const LicenseEntryWithLineBreaks(['quran_android'], _quranNotice);
  });
}

const _sqliteNotice =
    'SQLite is in the public domain. The unmodified amalgamation is compiled '
    'into the app as its database engine. https://sqlite.org';

const _quranNotice =
    'Page, juz, hizb and rub\' boundaries, ayah counts and surah names of '
    'the Madani 604-page mushaf are derived from quran_android (Quran for '
    'Android), licensed under the GNU General Public License v3.0. '
    'https://github.com/quran/quran_android';

/// App name, version, license, credits and source link.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    final version = appVersion;

    Future<void> copySource() async {
      final messenger = ScaffoldMessenger.of(context);
      await Clipboard.setData(const ClipboardData(text: sourceUrl));
      showSnack(messenger, l10n.aboutLinkCopied);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: withBottomInset(
          context,
          const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 24),
        ),
        children: [
          const Center(child: AppMark(size: 72)),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.appTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          Text(
            l10n.aboutVersion(version),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          Text(
            l10n.aboutDeveloper,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: c.muted),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.welcomeTagline,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: c.inkSoft, height: 1.7),
          ),
          const SizedBox(height: AppSpacing.xl),
          ListHeading(l10n.aboutLicenseTitle),
          ListCard(
            children: [
              ListRow(
                title: l10n.aboutLicense,
                subtitle: l10n.aboutLicenseHint,
              ),
              ListRow(
                title: l10n.aboutSource,
                subtitle: sourceUrl,
                trailing: IconButton(
                  tooltip: l10n.aboutCopyLink,
                  icon: Icon(Icons.copy, size: 18, color: c.muted),
                  onPressed: copySource,
                ),
                onTap: copySource,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ListHeading(l10n.aboutCredits),
          ListCard(
            children: [
              ListRow(
                title: l10n.aboutCreditQuran,
                subtitle: l10n.aboutCreditQuranHint,
              ),
              ListRow(
                title: l10n.aboutCreditFonts,
                subtitle: l10n.aboutCreditFontsHint,
              ),
              ListRow(
                title: l10n.aboutCreditSqlite,
                subtitle: l10n.aboutCreditSqliteHint,
              ),
              ListRow(
                title: l10n.aboutCreditReports,
                subtitle: l10n.aboutCreditReportsHint,
              ),
              ListRow(
                title: l10n.aboutPackages,
                onTap: () => showLicensePage(
                  context: context,
                  applicationName: l10n.appTitle,
                  applicationVersion: version,
                  applicationLegalese: l10n.aboutLegalese,
                ),
              ),
            ],
          ),
          ListNote(l10n.aboutPrivacy),
          if (ref.watch(updateSourceProvider).isAvailable)
            ListNote(l10n.aboutPrivacyBeta),
          const SizedBox(height: AppSpacing.lg),
          ListCard(
            children: [
              ListRow(
                title: l10n.feedbackTitle,
                onTap: () => openFeedback(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
