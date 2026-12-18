/// Pure Dart core of Rasikh: Quran structure and the scheduling engine.
///
/// Has no Flutter dependency so all logic can be unit-tested with `dart test`.
library;

export 'src/calendar/hijri.dart';
export 'src/calendar/local_date.dart';
export 'src/collection/collection.dart';
export 'src/engine/activity.dart' show Activity;
export 'src/engine/build_day_plan.dart' show buildDayPlan;
export 'src/engine/day_plan.dart';
export 'src/engine/item_states.dart';
export 'src/engine/projection.dart';
export 'src/log/event.dart';
export 'src/plan/cadence.dart';
export 'src/plan/plan.dart';
export 'src/plan/presets.dart';
export 'src/plan/rest_day.dart';
export 'src/plan/rule.dart';
export 'src/plan/selector.dart';
export 'src/plan/sizing.dart';
export 'src/quran/ayah_range.dart';
export 'src/quran/ayah_ref.dart';
export 'src/quran/madani_layout.dart';
export 'src/quran/mushaf_layout.dart';
export 'src/quran/quran.dart';
export 'src/quran/range_set.dart';
