import 'dart:io';

// Files go in "Vaibe Piano exports" in the home folder, where they are easy
// to find and to hand on.
class SessionExportDatasource {
  const SessionExportDatasource();

  Future<String> write(String name, String text) async {
    final home =
        Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.systemTemp.path;
    final folder = Directory(
      '$home${Platform.pathSeparator}Vaibe Piano exports',
    );
    await folder.create(recursive: true);
    final file = File('${folder.path}${Platform.pathSeparator}$name');
    await file.writeAsString(text);
    return file.path;
  }
}
