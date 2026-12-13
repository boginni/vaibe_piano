import '../../domain/dto/entities/sound/sound_entity.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../dto/models/sound_font_sounds_model.dart';

/// The sounds in memory, and what still needs each one.
class LoadedSoundsStore {
  SoundFontSoundsModel soundFontSounds = const SoundFontSoundsModel.none();

  /// Two SoundFonts give their sounds the same ids.
  int soundFontsOpened = 0;

  final Map<String, Future<LoadedSoundModel>> loads = {};
  final Map<SynthChannelEntity, String> playingByChannel = {};
  final Map<String, int> waitingCount = {};
  Set<String> preloaded = const {};

  /// How many times each channel picked a sound: only the last one counts.
  final Map<SynthChannelEntity, int> selectionCount = {};

  String loadKeyOf(SoundEntity sound) => '$soundFontsOpened:${sound.id}';

  bool isInUse(String loadKey) =>
      playingByChannel.containsValue(loadKey) ||
      waitingCount.containsKey(loadKey) ||
      preloaded.contains(loadKey);
}
