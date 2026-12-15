import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:media_playback_components/media_playback_components.dart';
import 'package:music_synth/music_synth.dart';
import 'package:platform_io/platform_io.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/music_xml_song_format.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/song_format_reader.dart';

import '../../../../fixtures/music_xml_fixture.dart';
import '../../../../fixtures/song_fixture.dart';

void main() {
  final reader = SongFormatReader(
    (_) async => utf8.encode(musicXmlFixture()),
    const [MusicXmlSongFormat()],
    BackgroundWorkDatasource.forThisPlatform(),
  );

  test('given a file no format reads then it can not be previewed', () {
    expect(reader.supports(MediaEntity.ofPath('/a/b.MusicXML')), isTrue);
    expect(reader.supports(MediaEntity.ofPath('/a/b.txt')), isFalse);
  });

  test(
    'given a score with a tie '
    'when it is turned into notes to play '
    'then the tied note is one, timed in seconds',
    () {
      final track = SongFormatReader.toSynth(songFixture()).tracks.first;

      expect(track.notes, [
        ...[0, 0.5, 60],
        ...[0, 2, 48],
        ...[0.5, 1, 62],
        ...[1, 3, 64],
        ...[1, 3, 67],
        ...[2, 3, 43],
      ]);
    },
  );

  test(
    'given a MusicXML file '
    'when it is opened '
    'then it makes sound from the start',
    () async {
      final song = await reader.open(
        MediaEntity.ofPath('/a/minuet.musicxml'),
        const SimpleSongSynth(),
      );
      final start = await song.render(0, 4000);
      song.close();

      expect(song.frames, greaterThan(0));
      expect(start.any((sample) => sample.abs() > 100), isTrue);
    },
  );
}
