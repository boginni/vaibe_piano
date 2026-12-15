import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../sound/controllers/sound_controller.dart';
import '../../sound/controllers/sound_font_preview_controller.dart';
import 'shell_hot_keys_controller.dart';

/// One SoundFont at a time beside the synth piano, which is always there. A
/// new one, picked or given to the app, is shown before it is added.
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

  /// The one shown is let go of first, so that two aren't read at once.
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
