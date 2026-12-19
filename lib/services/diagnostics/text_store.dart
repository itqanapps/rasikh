import 'dart:io';

/// A small piece of text kept between app runs, e.g. the error log.
abstract interface class TextStore {
  /// The stored text, or null if nothing was stored or it cannot be read.
  Future<String?> read();

  /// Replaces the stored text.
  Future<void> write(String text);
}

/// A [TextStore] backed by a file. Writes go to a temporary file first and
/// are then renamed, so a crash never leaves half a file.
class FileTextStore implements TextStore {
  FileTextStore(this.file);

  final File file;

  @override
  Future<String?> read() async {
    try {
      return await file.exists() ? await file.readAsString() : null;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(String text) async {
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(text, flush: true);
    await temp.rename(file.path);
  }
}

/// A [TextStore] in memory, for tests and as a harmless default.
class MemoryTextStore implements TextStore {
  MemoryTextStore([this.text]);

  String? text;

  @override
  Future<String?> read() async => text;

  @override
  Future<void> write(String text) async => this.text = text;
}
