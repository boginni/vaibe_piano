import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

class SongFileDatasource {
  const SongFileDatasource();

  Future<String?> pick({
    required String label,
    required List<String> extensions,
    String? initialDirectory,
  }) async {
    final file = await openFile(
      acceptedTypeGroups: [XTypeGroup(label: label, extensions: extensions)],
      initialDirectory: initialDirectory,
    );
    return file?.path;
  }

  Future<Uint8List> read(String path) => File(path).readAsBytes();

  bool exists(String path) => File(path).existsSync();

  bool folderExists(String path) => Directory(path).existsSync();
}
