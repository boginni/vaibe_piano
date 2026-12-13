import 'dart:io';
import 'dart:typed_data';

import 'package:feature_file_picker/feature_file_picker.dart';

class SongFileDatasource {
  const SongFileDatasource(this.picker);

  final FilePicker picker;

  Future<String?> pick({
    required String label,
    required List<String> extensions,
    String? initialDirectory,
  }) async {
    final file = await picker.pickFile(
      types: [FileTypeGroupEntity(label: label, extensions: extensions)],
      initialDirectory: initialDirectory,
    );

    return file?.path;
  }

  Future<Uint8List> read(String path) => File(path).readAsBytes();

  bool exists(String path) => File(path).existsSync();

  bool folderExists(String path) => Directory(path).existsSync();
}
