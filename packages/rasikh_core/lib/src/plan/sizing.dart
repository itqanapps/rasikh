import '../json.dart';

/// How much a rotation rule revises per active day.
sealed class Sizing {
  const Sizing();

  /// JSON representation.
  Json toJson();

  /// Parses a sizing; throws a [FormatException] if invalid.
  static Sizing fromJson(Json json) => switch (field<String>(json, 'type')) {
    'fixedCycle' => FixedCycle(_positive(field<int>(json, 'days'))),
    'fixedAmount' => FixedAmount(_positive(field<num>(json, 'pages'))),
    final type => throw FormatException('Unknown sizing', type),
  };

  static T _positive<T extends num>(T value) {
    if (value <= 0) throw FormatException('Sizing must be positive', value);
    return value;
  }
}

/// Finish the pool in [days] calendar days; the daily amount is computed.
final class FixedCycle extends Sizing {
  /// Creates the sizing.
  const FixedCycle(this.days);

  /// Cycle length in calendar days.
  final int days;

  @override
  Json toJson() => {'type': 'fixedCycle', 'days': days};

  @override
  bool operator ==(Object other) => other is FixedCycle && other.days == days;

  @override
  int get hashCode => Object.hash('fixedCycle', days);
}

/// Revise [pages] pages per active day; the cycle length is computed.
final class FixedAmount extends Sizing {
  /// Creates the sizing.
  const FixedAmount(this.pages);

  /// Pages per active day.
  final num pages;

  @override
  Json toJson() => {'type': 'fixedAmount', 'pages': pages};

  @override
  bool operator ==(Object other) =>
      other is FixedAmount && other.pages == pages;

  @override
  int get hashCode => Object.hash('fixedAmount', pages);
}
