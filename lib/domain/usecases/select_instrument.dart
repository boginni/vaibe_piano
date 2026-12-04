import '../entities/instrument.dart';
import '../repositories/instrument_repository.dart';

class SelectInstrument {
  const SelectInstrument(this._repository);

  final InstrumentRepository _repository;

  Future<void> call(Instrument instrument) =>
      _repository.selectInstrument(instrument);
}
