import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where export files are written to and read from. Replaced in tests.
final backupFilesProvider = Provider<BackupFiles>((ref) => SystemBackupFiles());

/// Saving and opening backup files.
abstract interface class BackupFiles {
  /// Lets the user choose where to save [bytes] as [fileName]; false if they
  /// cancelled.
  Future<bool> save(String fileName, Uint8List bytes);

  /// Lets the user pick a file and returns its content, or null if they
  /// cancelled.
  Future<Uint8List?> open();
}

/// The system file dialogs (Storage Access Framework on Android).
class SystemBackupFiles implements BackupFiles {
  @override
  Future<bool> save(String fileName, Uint8List bytes) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      ) !=
      null;

  @override
  Future<Uint8List?> open() async {
    final file = await FilePicker.pickFile();
    return file?.readAsBytes();
  }
}
