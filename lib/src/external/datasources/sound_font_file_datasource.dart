import 'dart:io';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'local_files_datasource.dart';

class SoundFontFileDatasource {
  const SoundFontFileDatasource(this.preferences, this.picker, this.files);

  static const _key = 'sound_font_path';
  static const _recentKey = 'sound_font_recent';
  static const _folderKey = 'sound_font_folder';
  static const _mostRecent = 10;

  final SharedPreferencesAsync preferences;
  final FilePicker picker;
  final LocalFilesDatasource files;

  Future<String?> pick({required String label}) async {
    final file = await picker.pickFile(
      types: [
        FileTypeGroupEntity(label: label, extensions: const ['sf2']),
      ],
      initialDirectory: await _pickedFrom(),
    );
    if (file != null) {
      await preferences.setString(_folderKey, File(file.path).parent.path);
    }
    return file?.path;
  }

  Future<String?> read() => preferences.getString(_key);

  // Where SoundFonts are picked from, not where the copies are kept.
  Future<String?> _pickedFrom() async {
    final folder = await preferences.getString(_folderKey);
    if (folder != null && Directory(folder).existsSync()) {
      return folder;
    }
    return _folder(await read());
  }

  Future<({String path, bool made})> keep(String path) =>
      files.keepSoundFont(path);

  Future<void> discard(String path) => File(path).delete();

  // In place of the file it is a copy of.
  Future<void> write(String path, {required String from}) async {
    final recent = await readRecent();
    await preferences.setString(_key, path);
    await preferences.setStringList(_recentKey, [
      path,
      ...recent.where((p) => p != path && p != from).take(_mostRecent - 1),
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
