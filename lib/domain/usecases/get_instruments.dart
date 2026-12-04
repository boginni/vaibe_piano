import '../entities/instrument.dart';
import '../repositories/instrument_repository.dart';

class GetInstruments {
  const GetInstruments(this._repository);

  final InstrumentRepository _repository;

  /// In menu order; the first is the default.
  List<Instrument> call() => _repository.listInstruments();
}
