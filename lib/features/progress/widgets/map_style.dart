import 'package:material_ui/material_ui.dart';
import 'package:rasikh_core/rasikh_core.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Fill color of a map cell in [state].
Color unitStateColor(AppColors c, UnitState state) => switch (state) {
  UnitState.notStarted => c.mapNotStarted,
  UnitState.partial => c.mapPartial,
  UnitState.consolidating => c.mapConsolidating,
  UnitState.established => c.mapEstablished,
  UnitState.due => c.mapDue,
};

/// Readable text color on a cell filled with [fill].
Color onUnitStateColor(AppColors c, Color fill) =>
    ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
    ? Colors.white
    : const Color(0xFF14181F);

/// Readable text color on a cell in [state]. A partial cell shows two
/// fills under its number, so the color that contrasts best with both wins.
Color onUnitState(AppColors c, UnitState state) {
  if (state != UnitState.partial) {
    return onUnitStateColor(c, unitStateColor(c, state));
  }
  double worst(Color text) => [
    c.mapNotStarted,
    c.mapPartial,
  ].map((fill) => _contrast(text, fill)).reduce((a, b) => a < b ? a : b);
  const dark = Color(0xFF14181F);
  return worst(Colors.white) > worst(dark) ? Colors.white : dark;
}

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return la > lb ? (la + 0.05) / (lb + 0.05) : (lb + 0.05) / (la + 0.05);
}

/// The thin line along the split of a partial cell, so the half shape reads
/// even where the two fills look alike.
Color partialEdgeColor(AppColors c) =>
    Color.lerp(c.mapPartial, onUnitState(c, UnitState.partial), 0.35)!;

/// The inner ring and corner dot that set due cells apart beyond their hue.
Color dueRingColor(Color fill) =>
    Color.lerp(fill, const Color(0xFF14181F), 0.35)!;

/// Item states use the map colors of the matching unit states.
UnitState unitStateOf(ItemState state) => switch (state) {
  ItemState.notStarted => UnitState.notStarted,
  ItemState.consolidating => UnitState.consolidating,
  ItemState.due => UnitState.due,
  ItemState.established => UnitState.established,
};

extension MapStateText on AppLocalizations {
  String unitStateLabel(UnitState state) => switch (state) {
    UnitState.notStarted => stateNotStarted,
    UnitState.partial => statePartial,
    UnitState.consolidating => stateConsolidating,
    UnitState.established => stateEstablished,
    UnitState.due => stateDue,
  };
}
