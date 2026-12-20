import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/play_along/recent_song_entity.dart';

class PlayAlongRecentStore extends ChangeNotifier
    implements ValueListenable<List<RecentSongEntity>> {
  List<RecentSongEntity> _songs = const [];

  List<RecentSongEntity> get songs => _songs;

  set songs(List<RecentSongEntity> newSongs) {
    _songs = newSongs;
    notifyListeners();
  }

  @override
  List<RecentSongEntity> get value => _songs;
}
