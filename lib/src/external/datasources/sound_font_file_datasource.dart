import 'dart:io';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SoundFontFileDatasource {
  const SoundFontFileDatasource(this.preferences, this.picker);

  static const _key = 'sound_font_path';
  static const _recentKey = 'sound_font_recent';
  static const _mostRecent = 10;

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

  Future<void> write(String path) async {
    final recent = await readRecent();
    await preferences.setString(_key, path);
    await preferences.setStringList(_recentKey, [
      path,
      ...recent.where((p) => p != path).take(_mostRecent - 1),
    ]);
  }

  Future<List<String>> readRecent() async {
    final current = await read();
    final recent = await preferences.getStringList(_recentKey) ?? [];
    return [
      if (current != null && !recent.contains(current)) current,
      ...recent,
    ].where((path) => File(path).existsSync()).toList();
  }

  static String? _folder(String? path) {
    if (path == null) {
      return null;
    }
    final folder = File(path).parent.path;
    return Directory(folder).existsSync() ? folder : null;
  }
}
