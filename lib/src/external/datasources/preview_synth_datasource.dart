import 'dart:io';
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';

import 'sound_font_file_datasource.dart';

// The synth previews are heard on: the player's SoundFont, read at the first
// preview, or the built-in synth when there is none or it can't be read.
class PreviewSynthDatasource {
  PreviewSynthDatasource(this.soundFontFile);

  final SoundFontFileDatasource soundFontFile;

  String? _path;
  SoundFontSynth? _soundFont;

  Future<SongSynth> open() async {
    final path = await soundFontFile.read();
    if (path != _path) {
      await _soundFont?.dispose();
      _soundFont = null;
      _path = path;
    }
    if (path == null) {
      return const SimpleSongSynth();
    }
    final soundFont = _soundFont ??= SoundFontSynth(
      loadSoundFont: () async =>
          ByteData.sublistView(await File(path).readAsBytes()),
    );
    try {
      await soundFont.instruments();
      return soundFont;
    } catch (_) {
      return const SimpleSongSynth();
    }
  }
}
