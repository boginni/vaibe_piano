import '../entities/audio_output.dart';

abstract interface class AudioOutputRepository {
  List<AudioOutput> listOutputs();

  /// Moves playback to [output], or to the system default when null.
  Future<void> selectOutput(AudioOutput? output);
}
