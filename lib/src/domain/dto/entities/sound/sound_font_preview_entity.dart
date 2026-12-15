import 'sound_entity.dart';
import 'sound_font_entity.dart';

/// A SoundFont read where it is, before it is added to the app.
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
