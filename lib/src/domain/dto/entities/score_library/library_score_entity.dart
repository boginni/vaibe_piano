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

  final String songId;

  final String title;
  final String composer;

  final String license;

  final List<String> instruments;

  final String fileName;
  final int bytes;
}
