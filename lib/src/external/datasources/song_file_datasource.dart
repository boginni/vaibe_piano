import 'dart:typed_data';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:platform_io/platform_io.dart';

import '../dto/models/song_path_model.dart';

class SongFileDatasource {
  const SongFileDatasource(this.picker, this.files);

  final FilePicker picker;
  final FileSystemDatasource files;

  Future<String?> pick({
    required String label,
    required List<String> extensions,
    String? initialDirectory,
  }) async {
    final file = await picker.pickFile(
      types: [FileTypeGroupEntity(label: label, extensions: extensions)],
      initialDirectory: initialDirectory,
    );

    if (file == null) {
      return null;
    }

    return SongPathModel.picked(file.path, name: file.name).path;
  }

  Future<Uint8List> read(String path) => files.readBytes(path);

  bool exists(String path) => files.fileExists(path);

  bool folderExists(String path) => files.folderExists(path);
}
