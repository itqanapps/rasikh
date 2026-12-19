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

/// Why an update could not be installed, in categories the user can act on.
enum UpdateFailureKind {
  /// The download failed, usually the connection.
  download,

  /// The download worked but the system did not install it.
  install,

  /// The tester cancelled (the installer, the sign-in, or left the screen).
  cancelled,

  /// The tester has to sign in again.
  signIn,

  /// There is no newer release to install.
  notAvailable,

  /// Anything else.
  other,
}

/// A failed update, with the platform's error code and message for the
/// error log.
class UpdateFailure implements Exception {
  const UpdateFailure(this.kind, {this.code, this.message});

  /// Maps the platform's [code] (a Firebase App Distribution error or
  /// update status name) to a [UpdateFailureKind].
  factory UpdateFailure.fromCode(String? code, [String? message]) {
    final kind = switch (code) {
      'DOWNLOAD_FAILURE' ||
      'DOWNLOAD_FAILED' ||
      'NETWORK_FAILURE' ||
      'NEW_RELEASE_CHECK_FAILED' => UpdateFailureKind.download,
      'INSTALLATION_FAILURE' || 'INSTALL_FAILED' => UpdateFailureKind.install,
      'INSTALLATION_CANCELED' ||
      'INSTALL_CANCELED' ||
      'UPDATE_CANCELED' ||
      'AUTHENTICATION_CANCELED' ||
      'HOST_ACTIVITY_INTERRUPTED' => UpdateFailureKind.cancelled,
      'AUTHENTICATION_FAILURE' => UpdateFailureKind.signIn,
      'UPDATE_NOT_AVAILABLE' ||
      'NEW_RELEASE_NOT_AVAILABLE' => UpdateFailureKind.notAvailable,
      _ => UpdateFailureKind.other,
    };
    return UpdateFailure(kind, code: code, message: message);
  }

  final UpdateFailureKind kind;
  final String? code;
  final String? message;

  @override
  String toString() =>
      'UpdateFailure(${code ?? kind.name})${message == null ? '' : ': $message'}';
}

/// Where new versions come from. Builds distributed through a store (e.g.
/// F-Droid) have none: the store's own client handles updates.
abstract interface class UpdateSource {
  /// Whether this build has an update source at all.
  bool get isAvailable;

  /// Asks for a newer version. When [interactive], the source may ask the
  /// user to sign in first; otherwise it stays quiet.
  Future<UpdateCheck> checkForUpdate({bool interactive = false});

  /// Downloads and installs the newer version. Returns null when it
  /// started, or why it failed.
  Future<UpdateFailure?> startUpdate();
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
  Future<UpdateFailure?> startUpdate() async =>
      const UpdateFailure(UpdateFailureKind.other, code: 'NO_SOURCE');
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
      final code = result?['code'];
      if (code is String) {
        final message = result?['message'];
        logError(
          'updates.check',
          UpdateFailure.fromCode(code, message is String ? message : null),
        );
      }
      return parseCheck(result);
    } on MissingPluginException {
      return const UpdateCheck(UpdateCheckStatus.unavailable);
    } on Object catch (e, s) {
      logError('updates.check', e, s);
      return const UpdateCheck(UpdateCheckStatus.failed);
    }
  }

  @override
  Future<UpdateFailure?> startUpdate() async {
    try {
      final failure = parseUpdate(
        await _channel.invokeMapMethod<String, Object?>('update'),
      );
      if (failure != null) logError('updates.install', failure);
      return failure;
    } on Object catch (e, s) {
      logError('updates.start', e, s);
      return UpdateFailure(UpdateFailureKind.other, message: '$e');
    }
  }

  /// Reads the platform's answer to `update`: `status` started, or failed
  /// with `code` and `message`. Returns null when the update started.
  static UpdateFailure? parseUpdate(Map<String, Object?>? result) {
    if (result?['status'] == 'started') return null;
    final code = result?['code'];
    final message = result?['message'];
    return UpdateFailure.fromCode(
      code is String ? code : null,
      message is String ? message : null,
    );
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
