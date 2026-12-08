import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/score_instrument_entity.dart';
import '../dto/entities/sound_entity.dart';
import '../dto/entities/synth_channel_entity.dart';

abstract interface class SoundRepository {
  Future<Result<void>> start();

  Future<Result<List<SoundEntity>>> listSounds();

  Future<Result<bool>> chooseSoundFont({required String label});

  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  );

  SoundEntity? soundFor(ScoreInstrumentEntity instrument);

  void dropChannel(SynthChannelEntity channel);

  Future<void> stop();
}
