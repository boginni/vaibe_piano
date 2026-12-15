import 'package:platform_io/platform_io.dart';

/// Files go in "Vaibe Piano exports", where they are easy to find and to
/// hand on: in the home folder on a computer, in the app's documents on a
/// phone or tablet (on iOS, the Files app shows them).
class SessionExportDatasource {
  const SessionExportDatasource(
    this.host,
    this.files,
    this.documents, {
    this.folderName = 'Vaibe Piano exports',
  });

  final HostPlatformDatasource host;
  final FileSystemDatasource files;
  final Future<String> Function() documents;
  final String folderName;

  Future<String> folder() async {
    final parent = host.platform.isDesktop
        ? host.homeFolder ?? host.temporaryFolder
        : await documents();

    if (parent == null) {
      throw const LocalFileException('There is no folder to export to');
    }

    return files.join(parent, folderName);
  }

  Future<String> write(String name, String text) async {
    final folder = await this.folder();

    await files.createFolder(folder);

    final path = files.join(folder, name);

    await files.writeString(path, text);

    return path;
  }
}
