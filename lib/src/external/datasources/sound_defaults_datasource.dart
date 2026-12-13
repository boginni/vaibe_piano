import '../../domain/dto/entities/sound/default_sound_settings_entity.dart';
import '../../domain/dto/entities/sound/sound_entity.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';

class SoundDefaultsDatasource {
  const SoundDefaultsDatasource();

  Future<DefaultSoundSettingsEntity> getDefaultSoundSettings() async =>
      const DefaultSoundSettingsEntity(
        sounds: [SoundEntity.synthPiano],
        playerSound: SoundEntity.synthPiano,
        playerChannel: SynthChannelEntity.input,
      );
}
