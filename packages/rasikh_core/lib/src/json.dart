import 'calendar/local_date.dart';
import 'quran/ayah_range.dart';
import 'quran/quran.dart';

/// JSON object type used by `toJson` / `fromJson`.
typedef Json = Map<String, Object?>;

/// Reads a required field of type [T], throwing a [FormatException] if it is
/// missing or of another type.
T field<T>(Json json, String key) {
  final value = json[key];
  if (value is T) return value;
  throw FormatException('Field "$key" missing or not a $T', json);
}

/// Reads an optional field of type [T].
T? optionalField<T>(Json json, String key) {
  final value = json[key];
  if (value == null || value is T) return value as T?;
  throw FormatException('Field "$key" is not a $T', json);
}

/// Reads a required JSON object field.
Json objectField(Json json, String key) =>
    field<Map<dynamic, dynamic>>(json, key).cast<String, Object?>();

/// Reads a required list-of-objects field.
List<Json> objectListField(Json json, String key) => [
  for (final item in field<List<dynamic>>(json, key))
    if (item is Map) item.cast<String, Object?>() else throw _notObject(key),
];

FormatException _notObject(String key) =>
    FormatException('Field "$key" must contain objects');

/// Reads a required ISO date field.
LocalDate dateField(Json json, String key) =>
    LocalDate.parse(field<String>(json, key));

/// Reads a required ISO date-time field.
DateTime dateTimeField(Json json, String key) {
  final raw = field<String>(json, key);
  final parsed = DateTime.tryParse(raw);
  if (parsed == null) throw FormatException('Invalid date-time', raw);
  return parsed;
}

/// Reads a required enum field by its name.
T enumField<T extends Enum>(Json json, String key, List<T> values) {
  final name = field<String>(json, key);
  for (final v in values) {
    if (v.name == name) return v;
  }
  throw FormatException('Unknown value for "$key"', name);
}

/// Validates and builds an ayah range from JSON numbers.
AyahRange parseRange(int start, int end) {
  if (start < 1 || end < start || end > Quran.ayahCount) {
    throw FormatException('Invalid ayah range', '[$start, $end]');
  }
  return AyahRange(start, end);
}
