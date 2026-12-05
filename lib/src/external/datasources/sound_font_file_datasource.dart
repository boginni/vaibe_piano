import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The SoundFont file the player chose, kept between runs.
class SoundFontFileDatasource {
  const SoundFontFileDatasource(this.preferences);

  static const _key = 'sound_font_path';

  final SharedPreferencesAsync preferences;

  Future<String?> pick({required String label}) async {
    final file = await openFile(
      acceptedTypeGroups: [
        XTypeGroup(label: label, extensions: const ['sf2']),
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
