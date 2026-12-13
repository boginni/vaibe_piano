import 'dart:io';

import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';
import 'local_files_datasource.dart';

class SoundFontFileDatasource {
  const SoundFontFileDatasource(
    this.preferences,
    this.picker,
    this.files, {
    this.recentLimit = 10,
  });

  final SharedPreferencesAsync preferences;
  final FilePicker picker;
  final LocalFilesDatasource files;
  final int recentLimit;

  Future<String?> pick({required String label}) async {
    final file = await picker.pickFile(
      types: [
        FileTypeGroupEntity(label: label, extensions: const ['sf2']),
      ],
      initialDirectory: await _pickedFrom(),
    );
    if (file != null) {
      await preferences.setString(
        PreferenceKeyEnum.soundFontFolder.key,
        File(file.path).parent.path,
      );
    }
    return file?.path;
  }

  Future<String?> read() =>
      preferences.getString(PreferenceKeyEnum.soundFontPath.key);

  // Where SoundFonts are picked from, not where the copies are kept.
  Future<String?> _pickedFrom() async {
    final folder = await preferences.getString(
      PreferenceKeyEnum.soundFontFolder.key,
    );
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
    await preferences.setString(PreferenceKeyEnum.soundFontPath.key, path);
    await preferences.setStringList(PreferenceKeyEnum.soundFontRecent.key, [
      path,
      ...recent.where((p) => p != path && p != from).take(recentLimit - 1),
    ]);
  }

  Future<List<String>> readRecent() async {
    final current = await read();
    final recent =
        await preferences.getStringList(
          PreferenceKeyEnum.soundFontRecent.key,
        ) ??
        [];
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
