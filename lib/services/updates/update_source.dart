import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../diagnostics/log_error.dart';

/// A newer version offered by the update source.
class UpdateInfo {
  const UpdateInfo({required this.version, this.build, this.notes});

  /// Version name, e.g. «0.2.0».
  final String version;

  /// Build number (Android version code), when known.
  final int? build;

  /// Release notes, when given.
  final String? notes;

  /// Identifies this exact release, e.g. for «skip this version».
  String get id => build == null ? version : '$version+$build';
}

/// The outcome of asking the update source.
enum UpdateCheckStatus {
  /// A newer version exists ([UpdateCheck.info]).
  available,

  /// This is the newest version.
  upToDate,

  /// The beta tester has to sign in first.
  signInRequired,

  /// This build has no update source.
  unavailable,

  /// The check failed (offline, server error, cancelled sign-in).
  failed,
}

class UpdateCheck {
  const UpdateCheck(this.status, [this.info]);

  final UpdateCheckStatus status;
  final UpdateInfo? info;
}

/// Where new versions come from. Builds distributed through a store (e.g.
/// F-Droid) have none: the store's own client handles updates.
abstract interface class UpdateSource {
  /// Whether this build has an update source at all.
  bool get isAvailable;

  /// Asks for a newer version. When [interactive], the source may ask the
  /// user to sign in first; otherwise it stays quiet.
  Future<UpdateCheck> checkForUpdate({bool interactive = false});

  /// Downloads and installs the newer version. Returns false if it could
  /// not be started.
  Future<bool> startUpdate();
}

/// No update source (store builds, tests).
class NoUpdateSource implements UpdateSource {
  const NoUpdateSource();

  @override
  bool get isAvailable => false;

  @override
  Future<UpdateCheck> checkForUpdate({bool interactive = false}) async =>
      const UpdateCheck(UpdateCheckStatus.unavailable);

  @override
  Future<bool> startUpdate() async => false;
}

/// An update source implemented on the platform side, reached through the
/// `rasikh/updates` channel. Only beta builds provide that channel; without
/// it every check reports [UpdateCheckStatus.unavailable].
class ChannelUpdateSource implements UpdateSource {
  const ChannelUpdateSource();

  static const _channel = MethodChannel('rasikh/updates');

  @override
  bool get isAvailable => true;

  @override
  Future<UpdateCheck> checkForUpdate({bool interactive = false}) async {
    try {
      final result = await _channel.invokeMapMethod<String, Object?>('check', {
        'interactive': interactive,
      });
      return parseCheck(result);
    } on MissingPluginException {
      return const UpdateCheck(UpdateCheckStatus.unavailable);
    } on Object catch (e, s) {
      logError('updates.check', e, s);
      return const UpdateCheck(UpdateCheckStatus.failed);
    }
  }

  @override
  Future<bool> startUpdate() async {
    try {
      return await _channel.invokeMethod<bool>('update') ?? false;
    } on Object catch (e, s) {
      logError('updates.start', e, s);
      return false;
    }
  }

  /// Reads the platform's answer: `status` plus, when a version is
  /// available, `version`, `build` and `notes`.
  static UpdateCheck parseCheck(Map<String, Object?>? result) {
    final status = UpdateCheckStatus.values.asNameMap()[result?['status']];
    if (status == null) return const UpdateCheck(UpdateCheckStatus.failed);
    if (status != UpdateCheckStatus.available) return UpdateCheck(status);
    final version = result!['version'];
    if (version is! String || version.isEmpty) {
      return const UpdateCheck(UpdateCheckStatus.failed);
    }
    final notes = result['notes'];
    return UpdateCheck(
      status,
      UpdateInfo(
        version: version,
        build: (result['build'] as num?)?.toInt(),
        notes: notes is String && notes.trim().isNotEmpty ? notes.trim() : null,
      ),
    );
  }
}

/// The build's update source. Overridden in `main` for beta builds.
final updateSourceProvider = Provider<UpdateSource>(
  (ref) => const NoUpdateSource(),
);
