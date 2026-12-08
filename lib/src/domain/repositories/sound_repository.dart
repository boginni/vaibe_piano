import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/score_instrument_entity.dart';
import '../dto/entities/sound_entity.dart';
import '../dto/entities/synth_channel_entity.dart';

abstract interface class SoundRepository {
  Future<Result<void>> start();

  // In menu order, the default first; ends with SoundEntity.synthPiano,
  // the only one until a SoundFont is chosen.
  Future<Result<List<SoundEntity>>> listSounds();

  // Asks for a SoundFont file and keeps it for the next runs once it reads.
  // False when the player cancels.
  Future<Result<bool>> chooseSoundFont({required String label});

  // The sound a channel plays. When a channel's selections overlap, only the
  // last one takes effect. Channels playing the same sound share it.
  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  );

  // The listed sound closest to the instrument: the program the score asks
  // for, else the one its name stands for; null when none fits.
  SoundEntity? soundFor(ScoreInstrumentEntity instrument);

  // A channel no longer played: its sound is freed once no channel uses it.
  void dropChannel(SynthChannelEntity channel);

  Future<void> stop();
}
