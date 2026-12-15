import 'package:platform_io/platform_io.dart';

/// Files go in "Vaibe Piano exports" in the home folder, where they are easy
/// to find and to hand on.
class SessionExportDatasource {
  const SessionExportDatasource(this.host, this.files);

  final HostPlatformDatasource host;
  final FileSystemDatasource files;

  String get folder {
    final home = host.homeFolder ?? host.temporaryFolder;

    if (home == null) {
      throw const LocalFileException('There is no folder to export to');
    }

    return files.join(home, 'Vaibe Piano exports');
  }

  Future<String> write(String name, String text) async {
    final folder = this.folder;

    await files.createFolder(folder);

    final path = files.join(folder, name);

    await files.writeString(path, text);

    return path;
  }
}
