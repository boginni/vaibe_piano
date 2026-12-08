import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/heard_pitch_entity.dart';
import '../dto/entities/microphone_entity.dart';
import '../dto/entities/midi_event.dart';
import '../dto/entities/pitch_settings_entity.dart';

// The microphone as an input: the note it hears played, as a key would be
// pressed and let go. The repository owns the listening.
abstract interface class MicrophoneInputRepository {
  Future<Result<List<MicrophoneEntity>>> listMicrophones();

  // Off the notes' path: starting can fail (permission, device). Once
  // started, a failure while listening comes to onFailure. The device is
  // the system default when null. onPitch hears every window, null in
  // silence, for a tuner.
  Future<Result<void>> watch({
    MicrophoneEntity? device,
    required void Function(MidiEvent event) onEvent,
    required void Function(HeardPitchEntity? pitch) onPitch,
    required void Function(Failure failure) onFailure,
  });

  // Lets go of the note it was hearing.
  Future<void> stopWatching();

  // How the pitch is found and cleaned, from the next window on.
  void usePitchSettings(PitchSettingsEntity settings);

  // The default until some were saved.
  Future<Result<PitchSettingsEntity>> savedPitchSettings();

  Future<Result<void>> savePitchSettings(PitchSettingsEntity settings);
}
