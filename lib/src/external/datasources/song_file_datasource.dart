import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

class SongFileDatasource {
  const SongFileDatasource();

  Future<String?> pick({
    required String label,
    required List<String> extensions,
  }) async {
    final file = await openFile(
      acceptedTypeGroups: [XTypeGroup(label: label, extensions: extensions)],
    );
    return file?.path;
  }

  Future<Uint8List> read(String path) => File(path).readAsBytes();
}
