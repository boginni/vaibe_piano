import 'dart:io';

class FileManagerDatasource {
  const FileManagerDatasource();

  // Made first if nothing was kept in it yet.
  Future<void> open(Directory folder) async {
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
