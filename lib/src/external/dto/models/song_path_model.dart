/// QUIRK: a browser's picked file is a nameless `blob:` URL.
///
/// QUIRK: the name rides in its fragment, which a fetch leaves out.
class SongPathModel {
  const SongPathModel(this.path);

  SongPathModel.picked(String path, {required String name})
    : path = path.startsWith('blob:')
          ? '$path#${Uri.encodeComponent(name)}'
          : path;

  final String path;

  bool get canReopen => !path.startsWith('blob:');

  String get fileName {
    final fragment = path.indexOf('#');

    final isNamedBlob = path.startsWith('blob:') && fragment >= 0;

    if (isNamedBlob) {
      return Uri.decodeComponent(path.substring(fragment + 1));
    }

    return path.split(RegExp(r'[/\\]')).last;
  }
}
