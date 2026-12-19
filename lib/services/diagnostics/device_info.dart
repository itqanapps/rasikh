import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The operating system and device model, attached to error log entries and
/// problem reports. Holds no user data.
class DeviceInfo {
  const DeviceInfo({required this.os, this.model});

  /// Used when nothing better is known (and in tests).
  static const unknown = DeviceInfo(os: 'unknown');

  /// E.g. «Android 14 (API 34)».
  final String os;

  /// E.g. «Google Pixel 7», when known.
  final String? model;

  static const _channel = MethodChannel('rasikh/device');

  /// Asks the platform for its version and model. Falls back to what Dart
  /// knows when the platform side is missing.
  static Future<DeviceInfo> load() async {
    try {
      final info = await _channel.invokeMapMethod<String, Object?>('info');
      if (info != null) {
        return DeviceInfo(os: '${info['os']}', model: info['model'] as String?);
      }
    } on Object {
      // Not available on this platform; use the fallback below.
    }
    return DeviceInfo(
      os: '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    );
  }
}

/// The device description. Overridden in `main` with the loaded value.
final deviceInfoProvider = Provider<DeviceInfo>((ref) => DeviceInfo.unknown);
