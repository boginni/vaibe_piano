import '../../../domain/dto/entities/devices/audio_output_entity.dart';

/// Only its name is saved: the id is found again when the output is used.
class AudioOutputModel extends AudioOutputEntity {
  const AudioOutputModel.fromSavedName(String name) : super(id: -1, name: name);
}
