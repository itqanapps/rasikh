import 'package:material_ui/material_ui.dart';

import 'tokens.dart';
import 'typography.dart';

/// Builds the app theme for [brightness] from the design tokens.
///
/// [arabic] selects the UI font order (see [buildTextTheme]).
ThemeData buildTheme(Brightness brightness, {required bool arabic}) {
  final c = brightness == Brightness.light ? AppColors.light : AppColors.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: c.primary,
        brightness: brightness,
      ).copyWith(
        primary: c.primary,
        onPrimary: brightness == Brightness.light ? Colors.white : c.background,
        primaryContainer: c.primarySoft,
        onPrimaryContainer: c.primary,
        surface: c.surface,
        onSurface: c.ink,
        onSurfaceVariant: c.muted,
        outline: c.line,
        outlineVariant: c.line,
        inverseSurface: c.ink,
        onInverseSurface: c.background,
      );
  final base = ThemeData(brightness: brightness, colorScheme: scheme);
  final textTheme = buildTextTheme(base.textTheme, arabic: arabic);
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(AppRadii.button),
  );
  final buttonText = textTheme.labelLarge!.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  return base.copyWith(
    scaffoldBackgroundColor: c.background,
    textTheme: textTheme,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: c.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
        side: BorderSide(color: c.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 44),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 44),
        shape: buttonShape,
        textStyle: buttonText.copyWith(fontWeight: FontWeight.w500),
        backgroundColor: c.surface,
        foregroundColor: c.ink,
        side: BorderSide(color: c.line),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        shape: buttonShape,
        textStyle: buttonText.copyWith(fontWeight: FontWeight.w500),
        foregroundColor: c.muted,
      ),
    ),
    switchTheme: _switchTheme(c, scheme),
    popupMenuTheme: PopupMenuThemeData(
      color: c.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: c.line),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.navBar,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.primarySoft,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? c.primary : c.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => textTheme.labelMedium!.copyWith(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.w400,
          color: states.contains(WidgetState.selected) ? c.primary : c.muted,
        ),
      ),
    ),
    extensions: [c],
  );
}

/// Switches with a clearly visible "off" state: a muted thumb and outline
/// instead of the faint default line color.
SwitchThemeData _switchTheme(AppColors c, ColorScheme scheme) {
  Color fade(Set<WidgetState> states, Color color) =>
      states.contains(WidgetState.disabled)
      ? color.withValues(alpha: 0.38)
      : color;
  return SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith(
      (states) => fade(
        states,
        states.contains(WidgetState.selected) ? scheme.onPrimary : c.muted,
      ),
    ),
    trackColor: WidgetStateProperty.resolveWith(
      (states) => fade(
        states,
        states.contains(WidgetState.selected) ? c.primary : c.background,
      ),
    ),
    trackOutlineColor: WidgetStateProperty.resolveWith(
      (states) => fade(
        states,
        states.contains(WidgetState.selected) ? c.primary : c.muted,
      ),
    ),
  );
}

/// Shortcuts to the app's theme extensions.
extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
