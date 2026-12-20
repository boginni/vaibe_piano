import 'sound_entity.dart';
import 'sound_font_entity.dart';

final class SoundFontPreviewEntity {
  const SoundFontPreviewEntity({
    required this.soundFont,
    required this.sizeInBytes,
    required this.sounds,
  });

  final SoundFontEntity soundFont;
  final int sizeInBytes;
  final List<SoundEntity> sounds;
}
