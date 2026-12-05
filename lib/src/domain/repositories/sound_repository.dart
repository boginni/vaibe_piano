import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/instrument_entity.dart';

abstract interface class SoundRepository {
  Future<Result<void>> start();

  // In menu order, the default first; ends with InstrumentEntity.synthPiano,
  // the only one until a SoundFont is chosen.
  Future<Result<List<InstrumentEntity>>> listInstruments();

  // Asks for a SoundFont file and keeps it for the next runs once it reads.
  // False when the player cancels.
  Future<Result<bool>> chooseSoundFont({required String label});

  // When selections overlap, only the last one takes effect.
  Future<Result<void>> selectInstrument(InstrumentEntity instrument);

  Future<void> stop();
}
