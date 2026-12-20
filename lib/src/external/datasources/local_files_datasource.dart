import 'package:platform_io/platform_io.dart';

import '../dto/models/records/kept_sound_font_record.dart';

class LocalFilesDatasource {
  const LocalFilesDatasource(
    this.support,
    this.files,
    this.host, {
    this.applicationId = 'dev.bfranca.vaibe_piano',
    this.preferencesFile = 'shared_preferences.json',
  });

  final Future<String> Function() support;
  final FileSystemDatasource files;
  final HostPlatformDatasource host;

  /// QUIRK: the APPLICATION_ID of linux/CMakeLists.txt.
  final String applicationId;
  final String preferencesFile;

  Future<void> prepare() async {
    if (host.platform != HostPlatformEnum.linux) {
      return;
    }

    final currentFolder = await support();
    final ownFolder = files.join(files.parentOf(currentFolder), applicationId);

    if (files.folderExists(ownFolder)) {
      return;
    }

    final staging = '$ownFolder.new';

    if (files.folderExists(staging)) {
      await files.deleteFolder(staging);
    }

    await files.createFolder(staging);

    final savedPreferences = files.join(currentFolder, preferencesFile);

    if (files.fileExists(savedPreferences)) {
      await files.copyFile(
        savedPreferences,
        files.join(staging, preferencesFile),
      );
    }

    await files.rename(staging, ownFolder);
  }

  bool get hasFolders => files.isWritable;

  Future<String> data() => support();

  Future<String> soundFonts() async =>
      files.join(await support(), 'soundfonts');

  /// Copies [path] into the app's folder unless it is there already.
  ///
  /// QUIRK: the copy keeps the original's date, telling apart files of one name.
  Future<KeptSoundFontRecord> keepSoundFont(String path) async {
    if (files.isWritable == false) {
      return KeptSoundFontRecord(path: path, isNewCopy: false);
    }

    final folder = await soundFonts();

    if (files.parentOf(files.absolute(path)) == files.absolute(folder)) {
      return KeptSoundFontRecord(path: path, isNewCopy: false);
    }

    final stat = files.stat(path);

    if (stat == null) {
      throw LocalFileException('There is no such file', path: path);
    }

    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final stem = dot <= 0 ? name : name.substring(0, dot);

    final type = dot <= 0 ? '' : name.substring(dot);
    var copy = files.join(folder, name);

    for (var i = 2; files.fileExists(copy); i++) {
      final copyStat = files.stat(copy);

      final isSameCopy =
          copyStat != null &&
          copyStat.size == stat.size &&
          _sameTime(copyStat.modified, stat.modified);

      if (isSameCopy) {
        return KeptSoundFontRecord(path: copy, isNewCopy: false);
      }

      copy = files.join(folder, '$stem ($i)$type');
    }

    await files.createFolder(folder);

    final staging = '$copy.new';

    try {
      await files.copyFile(path, staging);

      await files.setLastModified(staging, stat.modified);
      await files.rename(staging, copy);
    } catch (_) {
      if (files.fileExists(staging)) {
        await files.deleteFile(staging);
      }

      rethrow;
    }

    return KeptSoundFontRecord(path: copy, isNewCopy: true);
  }

  /// QUIRK: file systems keep the time to the second, or to two.
  static bool _sameTime(DateTime firstTime, DateTime secondTime) =>
      firstTime.difference(secondTime).abs() < const Duration(seconds: 3);
}
