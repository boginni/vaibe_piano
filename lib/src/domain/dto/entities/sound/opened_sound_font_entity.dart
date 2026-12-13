import 'sound_entity.dart';
import 'sound_font_entity.dart';

final class OpenedSoundFontEntity {
  const OpenedSoundFontEntity({
    required this.soundFont,
    required this.sounds,
    required this.defaultSound,
  });

  final SoundFontEntity soundFont;
  final List<SoundEntity> sounds;
  final SoundEntity defaultSound;
}
