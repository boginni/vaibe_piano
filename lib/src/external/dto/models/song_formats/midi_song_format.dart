import 'dart:typed_data';

import '../../../../domain/dto/entities/play_along/song_entity.dart';
import '../midi_file/midi_song_model.dart';
import 'song_format.dart';

class MidiSongFormat implements SongFormat {
  const MidiSongFormat();

  @override
  List<String> get extensions => const ['mid', 'midi'];

  @override
  SongEntity read(Uint8List bytes, {required String fileName}) =>
      MidiSongModel(bytes, fileName: fileName).entity;
}
