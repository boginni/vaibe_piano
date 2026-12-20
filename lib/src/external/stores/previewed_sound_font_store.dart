import 'package:music_synth/music_synth.dart';

import '../datasources/soloud_keys_datasource.dart';
import '../dto/models/sound_font_sounds_model.dart';

class PreviewedSoundFontStore {
  String? path;
  SoundFontKeySampler? sampler;
  SoundFontSoundsModel sounds = const SoundFontSoundsModel.none();

  final Map<String, Future<LoadedSoundModel>> loads = {};
}
