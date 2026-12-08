import '../../../domain/dto/entities/play_along/recent_song_entity.dart';

class RecentSongModel extends RecentSongEntity {
  const RecentSongModel({
    required super.path,
    required super.title,
    required super.openedAt,
  });

  factory RecentSongModel.fromJson(Map<String, dynamic> json) =>
      RecentSongModel(
        path: json['path'] as String,
        title: json['title'] as String,
        openedAt: DateTime.parse(json['openedAt'] as String),
      );

  static Map<String, dynamic> toJson(RecentSongEntity song) => {
    'path': song.path,
    'title': song.title,
    'openedAt': song.openedAt.toIso8601String(),
  };
}
