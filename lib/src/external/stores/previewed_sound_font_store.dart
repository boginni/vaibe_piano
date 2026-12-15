import 'package:music_synth/music_synth.dart';

import '../datasources/soloud_keys_datasource.dart';
import '../dto/models/sound_font_sounds_model.dart';

/// The SoundFont shown before it is added, apart from the one in use.
class PreviewedSoundFontStore {
  String? path;
  SoundFontKeySampler? sampler;
  SoundFontSoundsModel sounds = const SoundFontSoundsModel.none();

  /// By sound id: each is rendered once while the preview is open.
  final Map<String, Future<LoadedSoundModel>> loads = {};
}
