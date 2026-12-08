import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/recent_song_entity.dart';

void main() {
  RecentSongEntity song(String path) =>
      RecentSongEntity(path: path, title: 'x', openedAt: DateTime(2026));

  test(
    'given songs on Linux and on Windows '
    'when their folder is asked '
    'then it is where the file is, whichever slash the path uses',
    () {
      expect(song('/home/me/scores/a.mxl').folder, '/home/me/scores');
      expect(song('/a.mxl').folder, '/');
      expect(song(r'C:\Users\me\scores\a.mxl').folder, r'C:\Users\me\scores');
      expect(song(r'C:\a.mxl').folder, 'C:');
    },
  );
}
