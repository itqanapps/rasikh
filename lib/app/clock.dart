import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rasikh_core/rasikh_core.dart';

/// The current time; overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today's date. Refreshes itself at midnight.
final todayProvider = Provider<LocalDate>((ref) {
  final now = ref.watch(clockProvider)();
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(midnight.difference(now), ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return LocalDate.fromDateTime(now);
});
