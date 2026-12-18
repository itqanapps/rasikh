import '../calendar/local_date.dart';
import '../json.dart';
import '../quran/quran.dart';
import 'rest_day.dart';
import 'rule.dart';

/// What happens to a rotation when active days pass without revision.
enum MissedPolicy {
  /// Continue where the user stopped; the cycle simply ends later.
  shift,

  /// Continue where the user stopped and spread the rest of the cycle over
  /// the remaining active days.
  spread,

  /// Jump ahead as if the missed days had been done.
  skip,
}

/// Where rotation tasks should end.
enum Boundary {
  /// Exact amount, no snapping.
  ayah,

  /// End of a page.
  page,

  /// End of a rub'.
  rub,

  /// End of a hizb.
  hizb,

  /// End of a surah (falls back to a page end for long surahs).
  surah,
}

/// Unit of the daily new-memorization amount.
enum AmountUnit {
  /// Ayahs.
  ayahs,

  /// Pages.
  pages,
}

/// Daily new-memorization target (a suggestion).
final class NewTrack {
  /// Creates the new-memorization settings.
  const NewTrack({
    required this.enabled,
    this.unit = AmountUnit.ayahs,
    this.value = 5,
    this.startAt,
  });

  /// Parses the settings; throws a [FormatException] if invalid.
  factory NewTrack.fromJson(Json json) {
    final amount = objectField(json, 'amount');
    final value = field<int>(amount, 'value');
    if (value < 1) throw FormatException('Amount must be positive', value);
    final startAt = optionalField<int>(json, 'startAt');
    if (startAt != null && (startAt < 1 || startAt > Quran.ayahCount)) {
      throw FormatException('Invalid start ayah', startAt);
    }
    return NewTrack(
      enabled: field<bool>(json, 'enabled'),
      unit: enumField(amount, 'unit', AmountUnit.values),
      value: value,
      startAt: startAt,
    );
  }

  /// New memorization is off.
  static const NewTrack disabled = NewTrack(enabled: false);

  /// Whether new memorization is suggested.
  final bool enabled;

  /// Unit of [value].
  final AmountUnit unit;

  /// Daily amount in [unit].
  final int value;

  /// Global ayah index where new memorization starts while nothing has been
  /// memorized yet, or null for the first unmemorized ayah of the Quran.
  final int? startAt;

  /// JSON representation.
  Json toJson() => {
    'enabled': enabled,
    'amount': {'unit': unit.name, 'value': value},
    'startAt': ?startAt,
  };

  @override
  bool operator ==(Object other) =>
      other is NewTrack &&
      other.enabled == enabled &&
      other.unit == unit &&
      other.value == value &&
      other.startAt == startAt;

  @override
  int get hashCode => Object.hash(enabled, unit, value, startAt);
}

/// A memorization and revision plan.
final class Plan {
  /// Creates a plan.
  const Plan({
    required this.id,
    required this.name,
    this.newTrack = NewTrack.disabled,
    this.rules = const [],
    this.restDays = const [],
    this.missedPolicy = MissedPolicy.shift,
    this.boundary = Boundary.surah,
    required this.createdAt,
  });

  /// Parses a plan; throws a [FormatException] if invalid or of an
  /// unsupported [version].
  factory Plan.fromJson(Json json) {
    final version = field<int>(json, 'version');
    if (version != Plan.version) {
      throw FormatException('Unsupported plan version', version);
    }
    return Plan(
      id: field<String>(json, 'id'),
      name: field<String>(json, 'name'),
      newTrack: NewTrack.fromJson(objectField(json, 'newTrack')),
      rules: [for (final r in objectListField(json, 'rules')) Rule.fromJson(r)],
      restDays: [
        for (final r in objectListField(json, 'restDays')) RestDay.fromJson(r),
      ],
      missedPolicy: enumField(json, 'missedPolicy', MissedPolicy.values),
      boundary: enumField(json, 'boundary', Boundary.values),
      createdAt: dateField(json, 'createdAt'),
    );
  }

  /// Current JSON format version.
  static const int version = 1;

  /// Stable identifier.
  final String id;

  /// User-visible name.
  final String name;

  /// New-memorization settings.
  final NewTrack newTrack;

  /// Near and rotation rules.
  final List<Rule> rules;

  /// Rest-day entries.
  final List<RestDay> restDays;

  /// Missed-day policy for rotation rules.
  final MissedPolicy missedPolicy;

  /// Where rotation tasks should end.
  final Boundary boundary;

  /// Creation date.
  final LocalDate createdAt;

  /// Returns a copy with the given fields replaced.
  Plan copyWith({
    String? name,
    NewTrack? newTrack,
    List<Rule>? rules,
    List<RestDay>? restDays,
    MissedPolicy? missedPolicy,
    Boundary? boundary,
  }) => Plan(
    id: id,
    name: name ?? this.name,
    newTrack: newTrack ?? this.newTrack,
    rules: rules ?? this.rules,
    restDays: restDays ?? this.restDays,
    missedPolicy: missedPolicy ?? this.missedPolicy,
    boundary: boundary ?? this.boundary,
    createdAt: createdAt,
  );

  /// JSON representation, including the format [version].
  Json toJson() => {
    'version': version,
    'id': id,
    'name': name,
    'newTrack': newTrack.toJson(),
    'rules': [for (final r in rules) r.toJson()],
    'restDays': [for (final r in restDays) r.toJson()],
    'missedPolicy': missedPolicy.name,
    'boundary': boundary.name,
    'createdAt': createdAt.toIso(),
  };

  @override
  bool operator ==(Object other) =>
      other is Plan &&
      other.id == id &&
      other.name == name &&
      other.newTrack == newTrack &&
      _listEquals(other.rules, rules) &&
      _listEquals(other.restDays, restDays) &&
      other.missedPolicy == missedPolicy &&
      other.boundary == boundary &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    newTrack,
    Object.hashAll(rules),
    Object.hashAll(restDays),
    missedPolicy,
    boundary,
    createdAt,
  );
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
