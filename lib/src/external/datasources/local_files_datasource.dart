import 'dart:io';

class LocalFilesDatasource {
  const LocalFilesDatasource(
    this.support, {
    this.linux,
    this.applicationId = 'com.example.vaibe_piano',
    this.preferencesFile = 'shared_preferences.json',
  });

  final Future<Directory> Function() support;

  // Whether it is Linux, for tests; null for this system's.
  final bool? linux;

  // linux/CMakeLists.txt's APPLICATION_ID.
  final String applicationId;
  final String preferencesFile;

  // On Linux, path_provider takes ~/.local/share/<app id>, unless only the one
  // named after the program is there. That is where install.sh puts the app,
  // after deleting the folder, and with it everything saved. So the folder
  // with the app id is made, with what was saved copied to it. It appears
  // whole, by a rename: from then on it is the one read.
  Future<void> prepare() async {
    if (!(linux ?? Platform.isLinux)) {
      return;
    }
    final current = await support();
    final own = Directory(_join(current.parent.path, applicationId));
    if (own.existsSync()) {
      return;
    }
    final staging = Directory('${own.path}.new');
    if (staging.existsSync()) {
      await staging.delete(recursive: true);
    }
    await staging.create(recursive: true);
    final saved = File(_join(current.path, preferencesFile));
    if (saved.existsSync()) {
      await saved.copy(_join(staging.path, preferencesFile));
    }
    await staging.rename(own.path);
  }

  Future<Directory> data() => support();

  Future<Directory> soundFonts() async =>
      Directory(_join((await support()).path, 'soundfonts'));

  // The path of the app's own copy of the file, made unless it is there, and
  // whether it was. One already in the folder is its own copy.
  Future<({String path, bool made})> keepSoundFont(String path) async {
    final folder = await soundFonts();
    final original = File(path);
    if (original.absolute.parent.path == folder.absolute.path) {
      return (path: path, made: false);
    }
    final stat = original.statSync();
    final name = path.split(RegExp(r'[/\\]')).last;
    final dot = name.lastIndexOf('.');
    final (stem, type) = dot <= 0
        ? (name, '')
        : (name.substring(0, dot), name.substring(dot));
    var copy = File(_join(folder.path, name));
    for (var i = 2; copy.existsSync(); i++) {
      final kept = copy.statSync();
      if (kept.size == stat.size && _sameTime(kept.modified, stat.modified)) {
        return (path: copy.path, made: false);
      }
      copy = File(_join(folder.path, '$stem ($i)$type'));
    }
    await folder.create(recursive: true);
    final staging = File('${copy.path}.new');
    try {
      await original.copy(staging.path);
      // What tells another file of the same name from this one, later.
      await staging.setLastModified(stat.modified);
      await staging.rename(copy.path);
    } catch (_) {
      if (staging.existsSync()) {
        await staging.delete();
      }
      rethrow;
    }
    return (path: copy.path, made: true);
  }

  // File systems keep the time to the second, or to two.
  static bool _sameTime(DateTime a, DateTime b) =>
      a.difference(b).abs() < const Duration(seconds: 3);

  static String _join(String folder, String name) =>
      '$folder${Platform.pathSeparator}$name';
}
