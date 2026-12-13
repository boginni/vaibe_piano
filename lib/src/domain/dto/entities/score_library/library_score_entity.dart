class LibraryScoreEntity {
  const LibraryScoreEntity({
    required this.id,
    required this.songId,
    required this.title,
    required this.fileName,
    required this.bytes,
    this.composer = '',
    this.license = '',
    this.instruments = const [],
  });

  final String id;

  /// The song's, as if its file had been opened from the disk: practice on
  /// either is practice on the same song.
  final String songId;

  final String title;
  final String composer;

  /// Why it may be given out, shown with the score.
  final String license;

  final List<String> instruments;

  final String fileName;
  final int bytes;
}
