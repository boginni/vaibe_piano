import '../../domain/dto/entities/sound/sound_entity.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../dto/models/sound_font_sounds_model.dart';

class LoadedSoundsStore {
  SoundFontSoundsModel soundFontSounds = const SoundFontSoundsModel.none();

  /// QUIRK: two SoundFonts give their sounds the same ids.
  int soundFontsOpened = 0;

  final Map<String, Future<LoadedSoundModel>> loads = {};
  final Map<SynthChannelEntity, String> playingByChannel = {};
  final Map<String, int> waitingCount = {};
  Set<String> preloaded = const {};

  final Map<SynthChannelEntity, int> selectionCount = {};

  String loadKeyOf(SoundEntity sound) => '$soundFontsOpened:${sound.id}';

  bool isInUse(String loadKey) =>
      playingByChannel.containsValue(loadKey) ||
      waitingCount.containsKey(loadKey) ||
      preloaded.contains(loadKey);
}
