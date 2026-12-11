import 'dart:io';

// Files go in "Vaibe Piano exports" in the home folder, where they are easy
// to find and to hand on.
class SessionExportDatasource {
  const SessionExportDatasource();

  Directory get _folder {
    final home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.systemTemp.path;
    return Directory('$home${Platform.pathSeparator}Vaibe Piano exports');
  }

  Future<String> write(String name, String text) async {
    final folder = _folder;
    await folder.create(recursive: true);
    final file = File('${folder.path}${Platform.pathSeparator}$name');
    await file.writeAsString(text);
    return file.path;
  }

  // Shows the folder in the system's file manager, made first if no export
  // was written yet.
  Future<void> openFolder() async {
    final folder = _folder;
    await folder.create(recursive: true);
    final command = Platform.isWindows
        ? 'explorer'
        : Platform.isMacOS
        ? 'open'
        : 'xdg-open';
    final result = await Process.run(command, [folder.path]);
    // explorer exits with 1 even when it opened the folder.
    if (result.exitCode != 0 && !Platform.isWindows) {
      throw ProcessException(
        command,
        [folder.path],
        '${result.stderr}',
        result.exitCode,
      );
    }
  }
}
