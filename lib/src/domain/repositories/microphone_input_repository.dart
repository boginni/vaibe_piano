import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/heard_pitch_entity.dart';
import '../dto/entities/devices/microphone_entity.dart';
import '../dto/entities/midi_event.dart';
import '../dto/entities/devices/pitch_settings_entity.dart';

abstract interface class MicrophoneInputRepository {
  Future<Result<List<MicrophoneEntity>>> listMicrophones();

  Future<Result<void>> startListening({MicrophoneEntity? device});

  Stream<MidiEvent> watchNotes();

  Stream<Result<List<HeardPitchEntity>>> watchPitches();

  Future<Result<void>> stopListening();

  Future<Result<void>> usePitchSettings(PitchSettingsEntity settings);

  Future<Result<PitchSettingsEntity>> savedPitchSettings();

  Future<Result<void>> savePitchSettings(PitchSettingsEntity settings);
}
