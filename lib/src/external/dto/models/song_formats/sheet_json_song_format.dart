import 'dart:convert';
import 'dart:typed_data';

import '../../../../domain/dto/entities/song_entity.dart';
import '../song_model.dart';
import 'song_format.dart';

// A sheet.json written by music_transcriber.
class SheetJsonSongFormat implements SongFormat {
  const SheetJsonSongFormat();

  @override
  List<String> get extensions => const ['json'];

  @override
  SongEntity read(Uint8List bytes, {required String fileName}) =>
      SongModel.fromSheetJson(
        jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
        fallbackTitle: fileName,
      );
}
