import 'package:rasikh/services/updates/update_source.dart';

/// An update source answering with [result], recording calls.
class FakeUpdateSource implements UpdateSource {
  FakeUpdateSource([
    this.result = const UpdateCheck(UpdateCheckStatus.upToDate),
  ]);

  UpdateCheck result;

  /// What [startUpdate] answers; null means the update started.
  UpdateFailure? updateFailure;
  final checks = <bool>[];
  var updates = 0;

  @override
  bool get isAvailable => true;

  @override
  Future<UpdateCheck> checkForUpdate({bool interactive = false}) async {
    checks.add(interactive);
    return result;
  }

  @override
  Future<UpdateFailure?> startUpdate() async {
    updates++;
    return updateFailure;
  }
}

const newRelease = UpdateInfo(version: '0.2.0', build: 3, notes: 'Faster map');

const available = UpdateCheck(UpdateCheckStatus.available, newRelease);
