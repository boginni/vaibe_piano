import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/recent_song_entity.dart';

// The songs opened lately, the latest first.
class PlayAlongRecentStore extends ChangeNotifier
    implements ValueListenable<List<RecentSongEntity>> {
  List<RecentSongEntity> _songs = const [];

  List<RecentSongEntity> get songs => _songs;

  set songs(List<RecentSongEntity> value) {
    _songs = value;
    notifyListeners();
  }

  @override
  List<RecentSongEntity> get value => _songs;
}
