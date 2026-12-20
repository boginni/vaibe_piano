import '../play_along/song_entity.dart';

class WrittenSongEntity {
  const WrittenSongEntity({
    required this.id,
    required this.song,
    required this.updatedAt,
  });

  final String id;

  final SongEntity song;
  final DateTime updatedAt;
}
