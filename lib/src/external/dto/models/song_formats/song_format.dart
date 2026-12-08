import 'dart:typed_data';

import '../../../../domain/dto/entities/song_entity.dart';

abstract interface class SongFormat {
  List<String> get extensions;

  SongEntity read(Uint8List bytes, {required String fileName});
}
