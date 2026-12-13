import 'dart:io';

import '../dto/models/records/kept_sound_font_record.dart';

class LocalFilesDatasource {
  const LocalFilesDatasource(
    this.support, {
    this.linux,
    this.applicationId = 'com.example.vaibe_piano',
    this.preferencesFile = 'shared_preferences.json',
  });

  final Future<Directory> Function() support;

  /// Whether it is Linux, for tests; null for this system's.
  final bool? linux;

  /// linux/CMakeLists.txt's APPLICATION_ID.
  final String applicationId;
  final String preferencesFile;

  /// On Linux, path_provider takes ~/.local/share/(app id), unless only the one
  /// named after the program is there. That is where install.sh puts the app,
  /// after deleting the folder, and with it everything saved. So the folder
  /// with the app id is made, with what was saved copied to it. It appears
  /// whole, by a rename: from then on it is the one read.
  Future<void> prepare() async {
    if (!(linux ?? Platform.isLinux)) {
      return;
    }

    final currentFolder = await support();
    final ownFolder = Directory(
      _joinPath(currentFolder.parent.path, applicationId),
    );

    if (ownFolder.existsSync()) {
      return;
    }

    final staging = Directory('${ownFolder.path}.new');

    if (staging.existsSync()) {
      await staging.delete(recursive: true);
    }

    await staging.create(recursive: true);

    final savedPreferences = File(
      _joinPath(currentFolder.path, preferencesFile),
    );

    if (savedPreferences.existsSync()) {
      await savedPreferences.copy(_joinPath(staging.path, preferencesFile));
    }

    await staging.rename(ownFolder.path);
  }

  Future<Directory> data() => support();

  Future<Directory> soundFonts() async =>
      Directory(_joinPath((await support()).path, 'soundfonts'));

  /// The path of the app's own copy of the file, made unless it is there, and
  /// whether it was. One already in the folder is its own copy. It keeps the
  /// date of the original, which tells later another file of the same name
  /// from this one.
  Future<KeptSoundFontRecord> keepSoundFont(String path) async {
    final folder = await soundFonts();

    final original = File(path);

    if (original.absolute.parent.path == folder.absolute.path) {
      return KeptSoundFontRecord(path: path, isNewCopy: false);
    }

    final stat = original.statSync();

    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final stem = dot <= 0 ? name : name.substring(0, dot);

    final type = dot <= 0 ? '' : name.substring(dot);
    var copy = File(_joinPath(folder.path, name));

    for (var i = 2; copy.existsSync(); i++) {
      final copyStat = copy.statSync();

      if (copyStat.size == stat.size &&
          _sameTime(copyStat.modified, stat.modified)) {
        return KeptSoundFontRecord(path: copy.path, isNewCopy: false);
      }

      copy = File(_joinPath(folder.path, '$stem ($i)$type'));
    }

    await folder.create(recursive: true);

    final staging = File('${copy.path}.new');

    try {
      await original.copy(staging.path);

      await staging.setLastModified(stat.modified);
      await staging.rename(copy.path);
    } catch (_) {
      if (staging.existsSync()) {
        await staging.delete();
      }

      rethrow;
    }

    return KeptSoundFontRecord(path: copy.path, isNewCopy: true);
  }

  /// File systems keep the time to the second, or to two.
  static bool _sameTime(DateTime firstTime, DateTime secondTime) =>
      firstTime.difference(secondTime).abs() < const Duration(seconds: 3);

  static String _joinPath(String folder, String name) =>
      '$folder${Platform.pathSeparator}$name';
}
