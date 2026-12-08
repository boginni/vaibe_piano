import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/heard_pitch_entity.dart';
import '../dto/entities/microphone_entity.dart';
import '../dto/entities/midi_event.dart';
import '../dto/entities/pitch_settings_entity.dart';

abstract interface class MicrophoneInputRepository {
  Future<Result<List<MicrophoneEntity>>> listMicrophones();

  Future<Result<void>> watch({
    MicrophoneEntity? device,
    required void Function(MidiEvent event) onEvent,
    required void Function(HeardPitchEntity? pitch) onPitch,
    required void Function(Failure failure) onFailure,
  });

  Future<void> stopWatching();

  void usePitchSettings(PitchSettingsEntity settings);

  Future<Result<PitchSettingsEntity>> savedPitchSettings();

  Future<Result<void>> savePitchSettings(PitchSettingsEntity settings);
}
