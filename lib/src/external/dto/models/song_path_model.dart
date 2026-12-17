/// Where a song is, and its file's name. A browser's picked file is a
/// `blob:` URL with no name in it, so the name rides in its fragment, which a
/// fetch leaves out: `blob:https://…/3f2a…#Minuet%20in%20G.mxl`.
class SongPathModel {
  const SongPathModel(this.path);

  /// The path of a file picked as [name], keeping that name where the path
  /// has none.
  SongPathModel.picked(String path, {required String name})
    : path = path.startsWith('blob:')
          ? '$path#${Uri.encodeComponent(name)}'
          : path;

  final String path;

  /// Whether it can be opened again later: a browser's picked file is gone
  /// once the page reloads.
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
