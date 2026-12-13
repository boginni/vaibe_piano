import 'dart:io';

class FileManagerDatasource {
  const FileManagerDatasource();

  /// Made first if nothing was kept in it yet. The exit code says nothing on
  /// Windows: explorer exits with 1 even when it opened the folder.
  Future<void> open(Directory folder) async {
    await folder.create(recursive: true);
    final command = Platform.isWindows
        ? 'explorer'
        : Platform.isMacOS
        ? 'open'
        : 'xdg-open';
    final result = await Process.run(command, [folder.path]);

    final hasFailed = result.exitCode != 0 && !Platform.isWindows;

    if (hasFailed) {
      throw ProcessException(
        command,
        [folder.path],
        '${result.stderr}',
        result.exitCode,
      );
    }
  }
}
