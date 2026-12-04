import '../entities/instrument.dart';

abstract interface class InstrumentRepository {
  /// The instruments available once the sound is initialized, in menu
  /// order. The first is the one to start with.
  List<Instrument> listInstruments();

  /// Makes the keys play [instrument]. When several selections overlap, only
  /// the last one takes effect.
  Future<void> selectInstrument(Instrument instrument);
}
