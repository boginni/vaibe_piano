import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/instrument_entity.dart';

abstract interface class SoundRepository {
  Future<Result<void>> start();

  // In menu order, the default first; ends with InstrumentEntity.synthPiano.
  Future<Result<List<InstrumentEntity>>> listInstruments();

  // When selections overlap, only the last one takes effect.
  Future<Result<void>> selectInstrument(InstrumentEntity instrument);

  Future<void> stop();
}
