import 'package:platform_io/platform_io.dart';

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
