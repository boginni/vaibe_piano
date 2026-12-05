class RecentSongEntity {
  const RecentSongEntity({
    required this.path,
    required this.title,
    required this.openedAt,
  });

  final String path;
  final String title;
  final DateTime openedAt;

  // Paths are split on / (Linux) or \ (Windows).
  String get folder {
    final slash = path.lastIndexOf(RegExp(r'[/\\]'));
    return slash > 0 ? path.substring(0, slash) : path.substring(0, 1);
  }
}
