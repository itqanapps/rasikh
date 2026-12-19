import '../calendar/local_date.dart';
import '../json.dart';
import '../quran/ayah_range.dart';

/// The three tracks of a day plan.
enum Track {
  /// New memorization (حفظ جديد).
  newMemorization('new'),

  /// Near revision (مراجعة قريبة).
  near('near'),

  /// Far revision (مراجعة بعيدة), one task per rotation rule.
  far('far');

  const Track(this.jsonName);

  /// Name used in JSON.
  final String jsonName;

  /// Parses a JSON name; throws a [FormatException] if unknown.
  static Track fromJsonName(String name) => values.firstWhere(
    (t) => t.jsonName == name,
    orElse: () => throw FormatException('Unknown track', name),
  );
}

/// Where a [Revised] event was recorded from.
enum RevisionSource {
  /// A task's own actions on Today, or a manual log. Counts as progress on
  /// the day's near (or, with a rule id, far) task. Default for events
  /// without a `source` field.
  task,

  /// "Revised today" on the memorization map: a free revision that counts
  /// for item states but never completes a day's task.
  map,
}

/// How well imported material is known.
enum Strength {
  /// Known well.
  solid,

  /// Needs revision soon.
  weak,
}

/// An entry of the event log, the source of truth for all derived state.
///
/// Events are ordered by ([date], [createdAt]).
sealed class Event {
  const Event({required this.id, required this.date, required this.createdAt});

  /// Parses an event; throws a [FormatException] if invalid.
  factory Event.fromJson(Json json) {
    final id = field<String>(json, 'id');
    final date = dateField(json, 'date');
    final createdAt = dateTimeField(json, 'createdAt');
    AyahRange range() =>
        parseRange(field<int>(json, 'start'), field<int>(json, 'end'));
    return switch (field<String>(json, 'type')) {
      'memorized' => Memorized(
        id: id,
        date: date,
        createdAt: createdAt,
        range: range(),
      ),
      'revised' => Revised(
        id: id,
        date: date,
        createdAt: createdAt,
        range: range(),
        ruleId: optionalField<String>(json, 'ruleId'),
        source: json['source'] == null
            ? RevisionSource.task
            : enumField(json, 'source', RevisionSource.values),
      ),
      'imported' => Imported(
        id: id,
        date: date,
        createdAt: createdAt,
        range: range(),
        strength: enumField(json, 'strength', Strength.values),
      ),
      'unmarked' => Unmarked(
        id: id,
        date: date,
        createdAt: createdAt,
        range: range(),
      ),
      'skipped' => Skipped(
        id: id,
        date: date,
        createdAt: createdAt,
        track: Track.fromJsonName(field<String>(json, 'track')),
        ruleId: optionalField<String>(json, 'ruleId'),
      ),
      final type => throw FormatException('Unknown event type', type),
    };
  }

  /// Stable identifier (for edits and deletes).
  final String id;

  /// The day the event belongs to.
  final LocalDate date;

  /// When the event was recorded; orders events within a day.
  final DateTime createdAt;

  /// Type name used in JSON.
  String get type;

  /// Type-specific JSON fields.
  Json get _data;

  /// JSON representation.
  Json toJson() => {
    'type': type,
    'id': id,
    'date': date.toIso(),
    'createdAt': createdAt.toUtc().toIso8601String(),
    ..._data,
  };

  /// Orders events by date, then creation time.
  static int compare(Event a, Event b) {
    final byDate = a.date.compareTo(b.date);
    return byDate != 0 ? byDate : a.createdAt.compareTo(b.createdAt);
  }
}

/// An event that covers a range of ayahs.
sealed class RangeEvent extends Event {
  const RangeEvent({
    required super.id,
    required super.date,
    required super.createdAt,
    required this.range,
  });

  /// The ayahs concerned.
  final AyahRange range;

  @override
  Json get _data => {'start': range.start, 'end': range.end};
}

/// The user memorized [range] on [date].
final class Memorized extends RangeEvent {
  /// Creates the event.
  const Memorized({
    required super.id,
    required super.date,
    required super.createdAt,
    required super.range,
  });

  @override
  String get type => 'memorized';
}

/// The user revised [range] on [date], for rule [ruleId] or freely.
///
/// A task with several ranges is recorded as one event per range, in order.
final class Revised extends RangeEvent {
  /// Creates the event.
  const Revised({
    required super.id,
    required super.date,
    required super.createdAt,
    required super.range,
    this.ruleId,
    this.source = RevisionSource.task,
  });

  /// The rule whose task was done, or null for free revision.
  final String? ruleId;

  /// Where it was recorded from.
  final RevisionSource source;

  @override
  String get type => 'revised';

  /// `source` is written only when it is not the default, so events from
  /// tasks keep their original JSON.
  @override
  Json get _data => {
    ...super._data,
    'ruleId': ruleId,
    if (source != RevisionSource.task) 'source': source.name,
  };
}

/// Prior memorization entered by the user (onboarding or the map).
final class Imported extends RangeEvent {
  /// Creates the event.
  const Imported({
    required super.id,
    required super.date,
    required super.createdAt,
    required super.range,
    required this.strength,
  });

  /// How well it is known.
  final Strength strength;

  @override
  String get type => 'imported';

  @override
  Json get _data => {...super._data, 'strength': strength.name};
}

/// The user marked [range] as not memorized.
final class Unmarked extends RangeEvent {
  /// Creates the event.
  const Unmarked({
    required super.id,
    required super.date,
    required super.createdAt,
    required super.range,
  });

  @override
  String get type => 'unmarked';
}

/// The user confirmed "not today" for a [track] (and optionally one rule).
final class Skipped extends Event {
  /// Creates the event.
  const Skipped({
    required super.id,
    required super.date,
    required super.createdAt,
    required this.track,
    this.ruleId,
  });

  /// The skipped track.
  final Track track;

  /// The skipped rule, or null for the whole track.
  final String? ruleId;

  @override
  String get type => 'skipped';

  @override
  Json get _data => {'track': track.jsonName, 'ruleId': ruleId};
}
