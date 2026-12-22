import 'package:material_ui/material_ui.dart' show ThemeMode, TimeOfDay;
import 'package:rasikh_core/rasikh_core.dart' show CalendarSystem;

import '../shared/format/digits.dart';

export 'package:rasikh_core/rasikh_core.dart' show CalendarSystem;

/// UI language, with the digit style chosen when switching to it.
enum AppLanguage {
  ar(DigitStyle.arabicIndic),
  en(DigitStyle.western);

  const AppLanguage(this.defaultDigits);

  /// Digit style set when the user switches to this language.
  final DigitStyle defaultDigits;
}

/// Which calendars dates are shown in.
enum CalendarDisplay { hijri, gregorian, both }

/// A typed app setting stored as a string under [key].
///
/// Missing or unreadable stored values fall back to [defaultValue].
final class Setting<T> {
  /// Creates a setting with its codec.
  const Setting(this.key, this.defaultValue, this._decode, this._encode);

  /// Setting backed by an enum's names.
  static Setting<E> ofEnum<E extends Enum>(
    String key,
    E defaultValue,
    List<E> values,
  ) => Setting(
    key,
    defaultValue,
    (raw) => values.byName(raw),
    (value) => value.name,
  );

  /// Storage key.
  final String key;

  /// Value used when nothing valid is stored.
  final T defaultValue;

  final T Function(String raw) _decode;
  final String Function(T value) _encode;

  /// Reads the value from stored [values].
  T read(Map<String, String> values) {
    final raw = values[key];
    if (raw == null) return defaultValue;
    try {
      return _decode(raw);
    } on Object {
      return defaultValue;
    }
  }

  /// Encodes [value] for storage.
  String encode(T value) => _encode(value);
}

bool _parseBool(String raw) => switch (raw) {
  'true' => true,
  'false' => false,
  _ => throw FormatException('Not a bool', raw),
};

int _parseHijriOffset(String raw) {
  final value = int.parse(raw);
  if (value < -2 || value > 2) throw RangeError.range(value, -2, 2);
  return value;
}

int _parseWeekday(String raw) {
  final value = int.parse(raw);
  if (value < DateTime.monday || value > DateTime.sunday) {
    throw RangeError.range(value, DateTime.monday, DateTime.sunday);
  }
  return value;
}

TimeOfDay _parseTime(String raw) {
  final parts = raw.split(':');
  if (parts.length != 2) throw FormatException('Not HH:mm', raw);
  final hour = int.parse(parts[0]);
  final minute = int.parse(parts[1]);
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
    throw FormatException('Not HH:mm', raw);
  }
  return TimeOfDay(hour: hour, minute: minute);
}

String _formatTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// All app settings with their defaults.
abstract final class SettingKeys {
  /// UI language. Arabic by default.
  static final language = Setting.ofEnum(
    'language',
    AppLanguage.ar,
    AppLanguage.values,
  );

  /// How numbers are displayed. Arabic-Indic by default.
  static final digits = Setting.ofEnum(
    'digits',
    DigitStyle.arabicIndic,
    DigitStyle.values,
  );

  /// Light, dark or follow the system (default).
  static final themeMode = Setting.ofEnum(
    'themeMode',
    ThemeMode.system,
    ThemeMode.values,
  );

  /// Calendars shown for dates. Hijri by default.
  static final calendarDisplay = Setting.ofEnum(
    'calendarDisplay',
    CalendarDisplay.hijri,
    CalendarDisplay.values,
  );

  /// The calendar shown large when [calendarDisplay] is both.
  static final primaryCalendar = Setting.ofEnum(
    'primaryCalendar',
    CalendarSystem.hijri,
    CalendarSystem.values,
  );

  /// Hijri day adjustment, -2..2.
  static const hijriOffset = Setting<int>(
    'hijriOffset',
    0,
    _parseHijriOffset,
    _intToString,
  );

  /// First day of the week (ISO weekday, Monday 1 ... Sunday 7). Sunday by
  /// default.
  static const weekStart = Setting<int>(
    'weekStart',
    DateTime.sunday,
    _parseWeekday,
    _intToString,
  );

  /// Daily reminder on or off. On by default.
  static const notificationsEnabled = Setting<bool>(
    'notificationsEnabled',
    true,
    _parseBool,
    _boolToString,
  );

  /// Time of the daily reminder, stored as `HH:mm`.
  static const notificationTime = Setting<TimeOfDay>(
    'notificationTime',
    TimeOfDay(hour: 20, minute: 0),
    _parseTime,
    _formatTime,
  );

  /// Show the estimated completion date in stats. Off by default.
  static const estimatedCompletion = Setting<bool>(
    'estimatedCompletion',
    false,
    _parseBool,
    _boolToString,
  );

  /// Mushaf layout id. Only the Madani 604-page layout exists for now.
  static const mushafLayout = Setting<String>(
    'mushafLayout',
    'madani',
    _identity,
    _identity,
  );

  /// Whether first-run setup was completed or skipped.
  static const onboardingDone = Setting<bool>(
    'onboardingDone',
    false,
    _parseBool,
    _boolToString,
  );

  /// Whether the app tour was shown (finished or skipped).
  static const tourSeen = Setting<bool>(
    'tourSeen',
    false,
    _parseBool,
    _boolToString,
  );

  /// Show a prompt when a new version is found. On by default.
  static const updatePrompts = Setting<bool>(
    'updatePrompts',
    true,
    _parseBool,
    _boolToString,
  );

  /// When updates were last checked.
  static const updateLastCheck = Setting<DateTime?>(
    'updateLastCheck',
    null,
    DateTime.parse,
    _formatInstant,
  );

  /// No update prompt before this time («remind me later»).
  static const updateRemindAfter = Setting<DateTime?>(
    'updateRemindAfter',
    null,
    DateTime.parse,
    _formatInstant,
  );

  /// The version the user chose to skip.
  static const updateSkipped = Setting<String?>(
    'updateSkipped',
    null,
    _identity,
    _nullableIdentity,
  );

  /// When the scheduled reminders were last found wiped by the system;
  /// Today shows a note while it is set.
  static const reminderWipedAt = Setting<DateTime?>(
    'reminderWipedAt',
    null,
    DateTime.parse,
    _formatInstant,
  );

  /// When the user last dismissed the wiped-reminders note.
  static const reminderNoteDismissedAt = Setting<DateTime?>(
    'reminderNoteDismissedAt',
    null,
    DateTime.parse,
    _formatInstant,
  );

  /// The home-screen widget follows the wallpaper colors (Android 12+)
  /// instead of the app's teal. Off by default.
  static const widgetDynamicColors = Setting<bool>(
    'widgetDynamicColors',
    false,
    _parseBool,
    _boolToString,
  );

  /// Settings that belong to this installation rather than to the user's
  /// data: not exported, and kept when a backup is imported.
  static const deviceOnly = [
    tourSeen,
    updatePrompts,
    updateLastCheck,
    updateRemindAfter,
    updateSkipped,
    reminderWipedAt,
    reminderNoteDismissedAt,
    widgetDynamicColors,
  ];
}

String _intToString(int value) => value.toString();
String _boolToString(bool value) => value.toString();
String _identity(String value) => value;
String _nullableIdentity(String? value) => value ?? '';
String _formatInstant(DateTime? value) => value!.toUtc().toIso8601String();

/// An immutable snapshot of the stored settings.
final class AppSettings {
  /// Creates a snapshot from raw stored [values].
  const AppSettings([this.values = const {}]);

  /// Raw stored values by key (only keys that were set).
  final Map<String, String> values;

  /// Reads a typed [setting].
  T get<T>(Setting<T> setting) => setting.read(values);

  /// A copy with [setting] set to [value].
  AppSettings copyWith<T>(Setting<T> setting, T value) =>
      AppSettings({...values, setting.key: setting.encode(value)});

  AppLanguage get language => get(SettingKeys.language);
  DigitStyle get digits => get(SettingKeys.digits);
  ThemeMode get themeMode => get(SettingKeys.themeMode);
  CalendarDisplay get calendarDisplay => get(SettingKeys.calendarDisplay);
  CalendarSystem get primaryCalendar => get(SettingKeys.primaryCalendar);
  int get hijriOffset => get(SettingKeys.hijriOffset);
  int get weekStart => get(SettingKeys.weekStart);
  bool get notificationsEnabled => get(SettingKeys.notificationsEnabled);
  TimeOfDay get notificationTime => get(SettingKeys.notificationTime);
  bool get estimatedCompletion => get(SettingKeys.estimatedCompletion);
  String get mushafLayout => get(SettingKeys.mushafLayout);
  bool get onboardingDone => get(SettingKeys.onboardingDone);
  bool get tourSeen => get(SettingKeys.tourSeen);
  bool get updatePrompts => get(SettingKeys.updatePrompts);
  DateTime? get updateLastCheck => get(SettingKeys.updateLastCheck);
  DateTime? get updateRemindAfter => get(SettingKeys.updateRemindAfter);
  String? get updateSkipped => get(SettingKeys.updateSkipped);
  DateTime? get reminderWipedAt => get(SettingKeys.reminderWipedAt);
  DateTime? get reminderNoteDismissedAt =>
      get(SettingKeys.reminderNoteDismissedAt);
  bool get widgetDynamicColors => get(SettingKeys.widgetDynamicColors);
}
