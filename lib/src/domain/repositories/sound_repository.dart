import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/score_instrument_entity.dart';
import '../dto/entities/sound/sound_entity.dart';
import '../dto/entities/sound/synth_channel_entity.dart';

abstract interface class SoundRepository {
  Future<Result<void>> start();

  // Without the SoundFont it isn't read: only the synth piano is there.
  Future<Result<List<SoundEntity>>> listSounds({bool soundFont = true});

  Future<Result<bool>> chooseSoundFont({required String label});

  Future<Result<List<String>>> recentSoundFonts();

  Future<Result<bool>> useSoundFont(String path);

  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  );

  // Loaded ahead and kept, played or not, so that selecting one is instant.
  Future<Result<void>> keepLoaded(Set<SoundEntity> sounds);

  SoundEntity? soundFor(ScoreInstrumentEntity instrument);

  void dropChannel(SynthChannelEntity channel);

  Future<void> stop();
}
