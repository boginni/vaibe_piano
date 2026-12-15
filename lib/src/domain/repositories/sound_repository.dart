import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/score_instrument_entity.dart';
import '../dto/entities/sound/opened_sound_font_entity.dart';
import '../dto/entities/sound/sound_entity.dart';
import '../dto/entities/sound/sound_font_entity.dart';
import '../dto/entities/sound/default_sound_settings_entity.dart';
import '../dto/entities/sound/synth_channel_entity.dart';

abstract interface class SoundRepository {
  Future<Result<DefaultSoundSettingsEntity>> startAudio();

  Future<Result<List<SoundFontEntity>>> listSoundFontsByLastUsed();

  /// The one opened at start, or null when only the synth piano is wanted.
  Future<Result<SoundFontEntity?>> soundFontInUse();

  Future<Result<SoundFontEntity?>> pickSoundFontFile({required String label});

  Future<Result<OpenedSoundFontEntity>> openSoundFont(
    SoundFontEntity soundFont,
  );

  /// Only the built-in sounds are left, which the channels go back to.
  Future<Result<DefaultSoundSettingsEntity>> closeSoundFont();

  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  );

  Future<Result<void>> preloadSounds(Set<SoundEntity> sounds);

  SoundEntity chooseSoundForInstrument(
    ScoreInstrumentEntity instrument, {
    required SoundEntity playerSound,
  });

  void dropChannel(SynthChannelEntity channel);

  Result<void> stop();
}
