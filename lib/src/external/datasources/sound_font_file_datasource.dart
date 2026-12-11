import 'dart:io';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundFontFileDatasource {
  const SoundFontFileDatasource(this.preferences, this.picker);

  static const _key = 'sound_font_path';

  final SharedPreferencesAsync preferences;
  final FilePicker picker;

  Future<String?> pick({required String label}) async {
    final file = await picker.pickFile(
      types: [
        FileTypeGroupEntity(label: label, extensions: const ['sf2']),
      ],
      initialDirectory: _folder(await read()),
    );
    return file?.path;
  }

  Future<String?> read() => preferences.getString(_key);

  Future<void> write(String path) => preferences.setString(_key, path);

  static String? _folder(String? path) {
    if (path == null) {
      return null;
    }
    final folder = File(path).parent.path;
    return Directory(folder).existsSync() ? folder : null;
  }
}
