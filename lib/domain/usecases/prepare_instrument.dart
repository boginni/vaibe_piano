import '../repositories/sound_repository.dart';

class PrepareInstrument {
  const PrepareInstrument(this._repository);

  final SoundRepository _repository;

  Future<void> call() => _repository.initialize();
}
