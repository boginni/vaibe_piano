import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../../../../domain/dto/entities/song_entity.dart';
import '../music_xml/music_xml_song_model.dart';
import 'song_format.dart';

// MusicXML, plain (.musicxml, .xml) or compressed (.mxl).
class MusicXmlSongFormat implements SongFormat {
  const MusicXmlSongFormat();

  @override
  List<String> get extensions => const ['mxl', 'musicxml', 'xml'];

  @override
  SongEntity read(Uint8List bytes, {required String fileName}) =>
      MusicXmlSongModel.fromXml(
        _isZip(bytes) ? _unzip(bytes) : utf8.decode(bytes),
        fileName: fileName,
      );

  static bool _isZip(Uint8List bytes) =>
      bytes.length > 4 && bytes[0] == 0x50 && bytes[1] == 0x4B;

  // An .mxl names its score in META-INF/container.xml.
  static String _unzip(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final container = XmlDocument.parse(
      utf8.decode(archive.findFile('META-INF/container.xml')!.content),
    );
    final path = container
        .findAllElements('rootfile')
        .first
        .getAttribute('full-path')!;
    return utf8.decode(archive.findFile(path)!.content);
  }
}
