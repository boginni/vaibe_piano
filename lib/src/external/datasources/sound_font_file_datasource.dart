import 'package:feature_file_picker/feature_file_picker.dart';
import 'package:platform_io/platform_io.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';
import 'local_files_datasource.dart';
import '../dto/models/records/kept_sound_font_record.dart';

class SoundFontFileDatasource {
  const SoundFontFileDatasource(
    this.preferences,
    this.picker,
    this.files,
    this.fileSystem, {
    this.recentLimit = 10,
  });

  final SharedPreferencesAsync preferences;
  final FilePicker picker;
  final LocalFilesDatasource files;
  final FileSystemDatasource fileSystem;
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
        fileSystem.parentOf(file.path),
      );
    }

    return file?.path;
  }

  Future<String?> read() =>
      preferences.getString(PreferenceKeyEnum.soundFontPath.key);

  Future<void> forget() =>
      preferences.remove(PreferenceKeyEnum.soundFontPath.key);

  Future<String?> _pickedFrom() async {
    final folder = await preferences.getString(
      PreferenceKeyEnum.soundFontFolder.key,
    );

    final isFolderKept = folder != null && fileSystem.folderExists(folder);

    if (isFolderKept) {
      return folder;
    }

    final path = await read();

    if (path == null) {
      return null;
    }

    final pathFolder = fileSystem.parentOf(path);

    return fileSystem.folderExists(pathFolder) ? pathFolder : null;
  }

  Future<KeptSoundFontRecord> keep(String path) => files.keepSoundFont(path);

  Future<void> discard(String path) => fileSystem.deleteFile(path);

  Future<void> write(String path, {required String sourcePath}) async {
    final recentPaths = await readRecent();

    await preferences.setString(PreferenceKeyEnum.soundFontPath.key, path);
    await preferences.setStringList(PreferenceKeyEnum.soundFontRecent.key, [
      path,
      ...recentPaths
          .where((p) => p != path && p != sourcePath)
          .take(recentLimit - 1),
    ]);
  }

  Future<List<String>> readRecent() async {
    final currentPath = await read();
    final recentPaths =
        await preferences.getStringList(
          PreferenceKeyEnum.soundFontRecent.key,
        ) ??
        [];

    final isCurrentNew =
        currentPath != null && recentPaths.contains(currentPath) == false;

    return [
      if (isCurrentNew) currentPath,
      ...recentPaths,
    ].where(fileSystem.fileExists).toList();
  }
}
