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

/// The inner ring that sets due cells apart beyond their hue.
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
