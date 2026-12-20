import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../sound/controllers/sound_font_preview_controller.dart';
import 'shell_hot_keys_controller.dart';

class ShellSoundFontController {
  const ShellSoundFontController({
    required this.soundController,
    required this.previewController,
    required this.hotKeysController,
  });

  final SoundController soundController;
  final SoundFontPreviewController previewController;
  final ShellHotKeysController hotKeysController;

  Future<void> choose({required String label}) async {
    final soundFont = await soundController.pickSoundFont(label: label);

    if (soundFont != null) {
      await preview(soundFont);
    }
  }

  Future<void> preview(SoundFontEntity soundFont) =>
      previewController.open(soundFont);

  Future<void> add() async {
    final soundFont = previewController.store.soundFont;

    await previewController.close();

    if (soundFont != null) {
      await use(soundFont);
    }
  }

  Future<void> use(SoundFontEntity soundFont) async {
    await soundController.openSoundFont(soundFont);
    await hotKeysController.preloadSounds();
  }

  Future<void> letGo() async {
    await soundController.closeSoundFont();
    await hotKeysController.preloadSounds();
  }

  Future<void> closePreview() => previewController.close();
}
