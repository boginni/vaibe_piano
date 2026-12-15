import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:music_synth/music_synth.dart';
import 'package:platform_io/platform_io.dart';

import '../stores/preview_synth_store.dart';
import 'sound_font_file_datasource.dart';

/// The synth previews are heard on: the player's SoundFont, read at the first
/// preview, or the built-in synth when there is none or it can't be read.
class PreviewSynthDatasource {
  const PreviewSynthDatasource(
    this.soundFontFile,
    this.files, {
    required this.store,
  });

  final SoundFontFileDatasource soundFontFile;
  final FileSystemDatasource files;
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
          ByteData.sublistView(await files.readBytes(path)),
    );

    final readResult = await _tryReading(soundFont);

    return readResult.isFailure ? const SimpleSongSynth() : soundFont;
  }

  Future<Result<void>> _tryReading(SoundFontSynth soundFont) async {
    try {
      await soundFont.instruments();

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }
}
