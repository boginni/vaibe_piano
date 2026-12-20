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

  Future<Result<SoundFontEntity?>> soundFontInUse();

  Future<Result<SoundFontEntity?>> pickSoundFontFile({required String label});

  Future<Result<OpenedSoundFontEntity>> openSoundFont(
    SoundFontEntity soundFont,
  );

  Future<Result<DefaultSoundSettingsEntity>> closeSoundFont();

  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  );

  Future<Result<void>> preloadSounds(Set<SoundEntity> sounds);

  Future<Result<Map<String, SoundEntity>>> chooseSoundsByPart(
    Iterable<ScoreInstrumentEntity> instruments, {
    required SoundEntity playerSound,
  });

  Future<Result<void>> dropChannel(SynthChannelEntity channel);

  Future<Result<void>> stop();
}
