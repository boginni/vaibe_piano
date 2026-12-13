import 'sound_entity.dart';
import 'synth_channel_entity.dart';

final class DefaultSoundSettingsEntity {
  const DefaultSoundSettingsEntity({
    required this.sounds,
    required this.playerSound,
    required this.playerChannel,
  });

  final List<SoundEntity> sounds;
  final SoundEntity playerSound;
  final SynthChannelEntity playerChannel;
}
