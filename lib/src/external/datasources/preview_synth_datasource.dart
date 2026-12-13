import 'dart:io';
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';

import '../stores/preview_synth_store.dart';
import 'sound_font_file_datasource.dart';

/// The synth previews are heard on: the player's SoundFont, read at the first
/// preview, or the built-in synth when there is none or it can't be read.
class PreviewSynthDatasource {
  const PreviewSynthDatasource(this.soundFontFile, {required this.store});

  final SoundFontFileDatasource soundFontFile;
  final PreviewSynthStore store;

  Future<SongSynth> open() async {
    final path = await soundFontFile.read();

    if (path != store.soundFontPath) {
      await store.soundFontSynth?.dispose();

      store
        ..soundFontSynth = null
        ..soundFontPath = path;
    }

    if (path == null) {
      return const SimpleSongSynth();
    }

    final soundFont = store.soundFontSynth ??= SoundFontSynth(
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
