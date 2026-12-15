import 'package:platform_io/platform_io.dart';

class FileManagerDatasource {
  const FileManagerDatasource(this.host, this.files, this.processes);

  final HostPlatformDatasource host;
  final FileSystemDatasource files;
  final ProcessDatasource processes;

  /// Only a computer has a file manager to show a folder in.
  bool get canOpenFolders => host.platform.isDesktop;

  /// Made first if nothing was kept in it yet. The exit code says nothing on
  /// Windows: explorer exits with 1 even when it opened the folder.
  Future<void> open(String folder) async {
    await files.createFolder(folder);

    final isWindows = host.platform == HostPlatformEnum.windows;
    final command = switch (host.platform) {
      HostPlatformEnum.windows => 'explorer',
      HostPlatformEnum.macos => 'open',
      _ => 'xdg-open',
    };

    final result = await processes.run(command, [folder]);

    final hasFailed = result.exitCode != 0 && !isWindows;

    if (hasFailed) {
      throw LocalProcessException(
        command,
        [folder],
        result.stderr,
        result.exitCode,
      );
    }
  }
}
