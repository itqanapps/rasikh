import 'package:material_ui/material_ui.dart';

/// Font family names as registered in `pubspec.yaml`.
abstract final class AppFonts {
  /// Default UI text in Arabic.
  static const ui = 'NotoSansArabic';

  /// Screen and section titles.
  static const title = 'NotoKufiArabic';

  /// Quranic content only: surah names and ranges.
  static const quran = 'Amiri';

  /// Latin UI text.
  static const latin = 'Inter';
}

/// Spacing scale in logical pixels.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

/// Corner radii in logical pixels.
abstract final class AppRadii {
  static const double button = 12;
  static const double dayCell = 14;
  static const double cardSmall = 16;
  static const double card = 20;
}

/// Design colors that Material's [ColorScheme] has no slot for.
///
/// Read with `Theme.of(context).extension<AppColors>()!` or the
/// `context.colors` shortcut from `theme.dart`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.ink,
    required this.inkSoft,
    required this.muted,
    required this.line,
    required this.separator,
    required this.background,
    required this.surface,
    required this.navBar,
    required this.primary,
    required this.primarySoft,
    required this.due,
    required this.mapNotStarted,
    required this.mapPartial,
    required this.mapConsolidating,
    required this.mapEstablished,
    required this.mapDue,
    required this.trackNew,
    required this.trackNear,
    required this.trackFar,
  });

  /// Main text.
  final Color ink;

  /// Secondary emphasized text, e.g. card labels.
  final Color inkSoft;

  /// Metadata and hints.
  final Color muted;

  /// Borders and dividers.
  final Color line;

  /// The thin vertical separator between metadata items.
  final Color separator;

  final Color background;
  final Color surface;
  final Color navBar;
  final Color primary;
  final Color primarySoft;

  /// Something is due (attention, never alarm).
  final Color due;

  // Memorization map states. They differ in lightness, not only hue.
  final Color mapNotStarted;
  final Color mapPartial;
  final Color mapConsolidating;
  final Color mapEstablished;
  final Color mapDue;

  // Task tracks: new memorization, near revision, far revision.
  final Color trackNew;
  final Color trackNear;
  final Color trackFar;

  static const light = AppColors(
    ink: Color(0xFF14181F),
    inkSoft: Color(0xFF3A414A),
    muted: Color(0xFF5B6472),
    line: Color(0xFFE3E6EA),
    separator: Color(0xFFCDD2D8),
    background: Color(0xFFF5F6F7),
    surface: Color(0xFFFFFFFF),
    navBar: Color(0xFFFFFFFF),
    primary: Color(0xFF0E6B63),
    primarySoft: Color(0xFFE2F0ED),
    due: Color(0xFFC9791A),
    mapNotStarted: Color(0xFFE6E8EB),
    mapPartial: Color(0xFFA8D5CC),
    mapConsolidating: Color(0xFF3E9C8F),
    mapEstablished: Color(0xFF0E5E57),
    mapDue: Color(0xFFE9A23B),
    trackNew: Color(0xFF0E6B63),
    trackNear: Color(0xFF3E9C8F),
    trackFar: Color(0xFF8CC4BA),
  );

  static const dark = AppColors(
    ink: Color(0xFFE8EAED),
    inkSoft: Color(0xFFC5CBD3),
    muted: Color(0xFF9AA3AE),
    line: Color(0xFF2A3038),
    separator: Color(0xFF3A414A),
    background: Color(0xFF0F1215),
    surface: Color(0xFF171B20),
    navBar: Color(0xFF13171B),
    primary: Color(0xFF4FB3A6),
    primarySoft: Color(0xFF16322F),
    due: Color(0xFFE9A23B),
    // Lightness rises with how settled material is; due keeps its hue but
    // is toned down to stay calm on the dark background.
    mapNotStarted: Color(0xFF252B32),
    mapPartial: Color(0xFF2B4F49),
    mapConsolidating: Color(0xFF2F8074),
    mapEstablished: Color(0xFF6CBDB0),
    mapDue: Color(0xFFD99A3C),
    trackNew: Color(0xFF7CC7BB),
    trackNear: Color(0xFF4FB3A6),
    trackFar: Color(0xFF2F6F67),
  );

  @override
  AppColors copyWith({
    Color? ink,
    Color? inkSoft,
    Color? muted,
    Color? line,
    Color? separator,
    Color? background,
    Color? surface,
    Color? navBar,
    Color? primary,
    Color? primarySoft,
    Color? due,
    Color? mapNotStarted,
    Color? mapPartial,
    Color? mapConsolidating,
    Color? mapEstablished,
    Color? mapDue,
    Color? trackNew,
    Color? trackNear,
    Color? trackFar,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      separator: separator ?? this.separator,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      navBar: navBar ?? this.navBar,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      due: due ?? this.due,
      mapNotStarted: mapNotStarted ?? this.mapNotStarted,
      mapPartial: mapPartial ?? this.mapPartial,
      mapConsolidating: mapConsolidating ?? this.mapConsolidating,
      mapEstablished: mapEstablished ?? this.mapEstablished,
      mapDue: mapDue ?? this.mapDue,
      trackNew: trackNew ?? this.trackNew,
      trackNear: trackNear ?? this.trackNear,
      trackFar: trackFar ?? this.trackFar,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      ink: l(ink, other.ink),
      inkSoft: l(inkSoft, other.inkSoft),
      muted: l(muted, other.muted),
      line: l(line, other.line),
      separator: l(separator, other.separator),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      navBar: l(navBar, other.navBar),
      primary: l(primary, other.primary),
      primarySoft: l(primarySoft, other.primarySoft),
      due: l(due, other.due),
      mapNotStarted: l(mapNotStarted, other.mapNotStarted),
      mapPartial: l(mapPartial, other.mapPartial),
      mapConsolidating: l(mapConsolidating, other.mapConsolidating),
      mapEstablished: l(mapEstablished, other.mapEstablished),
      mapDue: l(mapDue, other.mapDue),
      trackNew: l(trackNew, other.trackNew),
      trackNear: l(trackNear, other.trackNear),
      trackFar: l(trackFar, other.trackFar),
    );
  }
}
