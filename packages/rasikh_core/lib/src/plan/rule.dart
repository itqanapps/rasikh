import '../calendar/local_date.dart';
import '../json.dart';
import 'cadence.dart';
import 'selector.dart';
import 'sizing.dart';

/// Kind of a revision rule, derived from its selector.
enum RuleKind {
  /// Near revision of recently memorized material.
  near,

  /// Far revision: a rotation over a pool.
  rotation,
}

/// A revision rule: selector + cadence (+ sizing for rotations).
final class Rule {
  /// Creates a rule. Rotation rules require a [sizing]; near rules must not
  /// have one. Throws an [ArgumentError] otherwise.
  Rule({
    required this.id,
    this.label,
    required this.selector,
    this.cadence = const DailyCadence(),
    this.sizing,
    required this.createdAt,
  }) {
    if (selector.isNear != (sizing == null)) {
      throw ArgumentError(
        selector.isNear
            ? 'Near rules have no sizing'
            : 'Rotation rules need a sizing',
      );
    }
  }

  /// Parses a rule; throws a [FormatException] if invalid.
  factory Rule.fromJson(Json json) {
    final sizing = optionalField<Map<dynamic, dynamic>>(json, 'sizing');
    try {
      return Rule(
        id: field<String>(json, 'id'),
        label: optionalField<String>(json, 'label'),
        selector: Selector.fromJson(objectField(json, 'selector')),
        cadence: Cadence.fromJson(objectField(json, 'cadence')),
        sizing: sizing == null
            ? null
            : Sizing.fromJson(sizing.cast<String, Object?>()),
        createdAt: dateField(json, 'createdAt'),
      );
    } on ArgumentError catch (e) {
      throw FormatException(e.message.toString(), json);
    }
  }

  /// Stable identifier, referenced by `Revised` and `Skipped` events.
  final String id;

  /// Optional user label.
  final String? label;

  /// What material the rule covers.
  final Selector selector;

  /// On which days it applies.
  final Cadence cadence;

  /// Daily amount or cycle length (rotation rules only).
  final Sizing? sizing;

  /// Date from which the rule is in effect; also the start of a rotation's
  /// first cycle.
  final LocalDate createdAt;

  /// Near or rotation, from the selector.
  RuleKind get kind => selector.isNear ? RuleKind.near : RuleKind.rotation;

  /// JSON representation.
  Json toJson() => {
    'id': id,
    'label': label,
    'selector': selector.toJson(),
    'cadence': cadence.toJson(),
    'sizing': sizing?.toJson(),
    'createdAt': createdAt.toIso(),
  };

  @override
  bool operator ==(Object other) =>
      other is Rule &&
      other.id == id &&
      other.label == label &&
      other.selector == selector &&
      other.cadence == cadence &&
      other.sizing == sizing &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, label, selector, cadence, sizing, createdAt);
}
