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

  /// The path of the folder the app keeps its data in.
  final Future<String> Function() support;
  final FileSystemDatasource files;
  final HostPlatformDatasource host;

  /// linux/CMakeLists.txt's APPLICATION_ID.
  final String applicationId;
  final String preferencesFile;

  /// On Linux, path_provider takes ~/.local/share/(app id), unless only the one
  /// named after the program is there. That is where install.sh puts the app,
  /// after deleting the folder, and with it everything saved. So the folder
  /// with the app id is made, with what was saved copied to it. It appears
  /// whole, by a rename: from then on it is the one read.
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

  /// Whether the app has folders of its own, which a browser doesn't.
  bool get hasFolders => files.isWritable;

  Future<String> data() => support();

  Future<String> soundFonts() async =>
      files.join(await support(), 'soundfonts');

  /// The path of the app's own copy of the file, made unless it is there, and
  /// whether it was. One already in the folder is its own copy. It keeps the
  /// date of the original, which tells later another file of the same name
  /// from this one. Where files can't be written, as in a browser, the file
  /// is its own copy.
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

  /// File systems keep the time to the second, or to two.
  static bool _sameTime(DateTime firstTime, DateTime secondTime) =>
      firstTime.difference(secondTime).abs() < const Duration(seconds: 3);
}
