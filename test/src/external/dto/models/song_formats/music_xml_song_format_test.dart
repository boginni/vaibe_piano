import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/music_xml_song_format.dart';

import '../../../../fixtures/music_xml_fixture.dart';

void main() {
  Uint8List mxl() {
    final archive = Archive()
      ..add(
        ArchiveFile.bytes(
          'META-INF/container.xml',
          utf8.encode(
            '<container><rootfiles> '
            '<rootfile full-path="music/minuet.xml"/> '
            '</rootfiles></container>',
          ),
        ),
      )
      ..add(
        ArchiveFile.bytes('music/minuet.xml', utf8.encode(musicXmlFixture())),
      );
    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  test(
    'given a compressed .mxl '
    'when it is read '
    'then the score its container names is the song',
    () {
      final song = const MusicXmlSongFormat().read(
        mxl(),
        fileName: 'minuet.mxl',
      );

      expect(song.title, 'Minuet');
      expect(song.score.bars, 2);
    },
  );

  test(
    'given a plain .musicxml '
    'when it is read '
    'then it is the same song',
    () {
      final song = const MusicXmlSongFormat().read(
        utf8.encode(musicXmlFixture()),
        fileName: 'minuet.musicxml',
      );

      expect(song.title, 'Minuet');
    },
  );
}
