import 'dart:typed_data';

import '../../../../domain/dto/entities/play_along/song_entity.dart';

abstract interface class SongFormat {
  static SongFormat ofFile(String name, List<SongFormat> formats) {
    final extension = name.contains('.')
        ? name.split('.').last.toLowerCase()
        : '';

    return formats.firstWhere(
      (f) => f.extensions.contains(extension),
      orElse: () => throw UnsupportedError('No song format reads .$extension'),
    );
  }

  List<String> get extensions;

  SongEntity read(Uint8List bytes, {required String fileName});
}
