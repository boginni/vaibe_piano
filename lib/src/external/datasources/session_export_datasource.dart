import 'dart:io';

/// Files go in "Vaibe Piano exports" in the home folder, where they are easy
/// to find and to hand on.
class SessionExportDatasource {
  const SessionExportDatasource();

  Directory get folder {
    final home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.systemTemp.path;

    return Directory('$home${Platform.pathSeparator}Vaibe Piano exports');
  }

  Future<String> write(String name, String text) async {
    final folder = this.folder;

    await folder.create(recursive: true);

    final file = File('${folder.path}${Platform.pathSeparator}$name');

    await file.writeAsString(text);

    return file.path;
  }
}
