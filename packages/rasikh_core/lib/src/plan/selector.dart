import '../json.dart';
import '../quran/range_set.dart';

/// Which material a rule works on.
///
/// Near selectors pick recently memorized material; rotation selectors define
/// the pool of a far-revision rotation.
sealed class Selector {
  const Selector();

  /// Whether this is a near-revision selector (otherwise a rotation pool).
  bool get isNear;

  /// JSON representation.
  Json toJson();

  /// Parses a selector; throws a [FormatException] if invalid.
  static Selector fromJson(Json json) {
    int n() => _positive(json, 'n');
    return switch (field<String>(json, 'type')) {
      'memDays' => MemDaysSelector(n()),
      'calDays' => CalDaysSelector(n()),
      'lastPages' => LastPagesSelector(n()),
      'established' => const EstablishedSelector(),
      'allMemorized' => const AllMemorizedSelector(),
      'fixedRange' => FixedRangeSelector(
        RangeSet([
          for (final r in field<List<dynamic>>(json, 'ranges'))
            if (r case [int start, int end])
              parseRange(start, end)
            else
              throw FormatException('Invalid range', r),
        ]),
      ),
      final type => throw FormatException('Unknown selector', type),
    };
  }

  static int _positive(Json json, String key) {
    final value = field<int>(json, key);
    if (value < 1) throw FormatException('"$key" must be positive', json);
    return value;
  }
}

/// Ranges memorized on the last [n] days the user memorized on.
final class MemDaysSelector extends Selector {
  /// Creates the selector.
  const MemDaysSelector(this.n);

  /// Number of memorization days.
  final int n;

  @override
  bool get isNear => true;

  @override
  Json toJson() => {'type': 'memDays', 'n': n};

  @override
  bool operator ==(Object other) => other is MemDaysSelector && other.n == n;

  @override
  int get hashCode => Object.hash('memDays', n);
}

/// Ranges memorized in the last [n] calendar days.
final class CalDaysSelector extends Selector {
  /// Creates the selector.
  const CalDaysSelector(this.n);

  /// Number of calendar days.
  final int n;

  @override
  bool get isNear => true;

  @override
  Json toJson() => {'type': 'calDays', 'n': n};

  @override
  bool operator ==(Object other) => other is CalDaysSelector && other.n == n;

  @override
  int get hashCode => Object.hash('calDays', n);
}

/// The most recently memorized [n] pages.
final class LastPagesSelector extends Selector {
  /// Creates the selector.
  const LastPagesSelector(this.n);

  /// Number of pages.
  final int n;

  @override
  bool get isNear => true;

  @override
  Json toJson() => {'type': 'lastPages', 'n': n};

  @override
  bool operator ==(Object other) => other is LastPagesSelector && other.n == n;

  @override
  int get hashCode => Object.hash('lastPages', n);
}

/// Rotation over established material (memorized and no longer
/// consolidating).
final class EstablishedSelector extends Selector {
  /// Creates the selector.
  const EstablishedSelector();

  @override
  bool get isNear => false;

  @override
  Json toJson() => {'type': 'established'};

  @override
  bool operator ==(Object other) => other is EstablishedSelector;

  @override
  int get hashCode => 'established'.hashCode;
}

/// Rotation over everything memorized.
final class AllMemorizedSelector extends Selector {
  /// Creates the selector.
  const AllMemorizedSelector();

  @override
  bool get isNear => false;

  @override
  Json toJson() => {'type': 'allMemorized'};

  @override
  bool operator ==(Object other) => other is AllMemorizedSelector;

  @override
  int get hashCode => 'allMemorized'.hashCode;
}

/// Rotation over the memorized part of fixed [ranges].
final class FixedRangeSelector extends Selector {
  /// Creates the selector.
  const FixedRangeSelector(this.ranges);

  /// The ranges the rotation is limited to.
  final RangeSet ranges;

  @override
  bool get isNear => false;

  @override
  Json toJson() => {
    'type': 'fixedRange',
    'ranges': [
      for (final r in ranges.ranges) [r.start, r.end],
    ],
  };

  @override
  bool operator ==(Object other) =>
      other is FixedRangeSelector && other.ranges == ranges;

  @override
  int get hashCode => Object.hash('fixedRange', ranges);
}
