import '../../../domain/dto/entities/devices/audio_output_entity.dart';

class AudioOutputModel extends AudioOutputEntity {
  const AudioOutputModel.fromSavedName(String name) : super(id: -1, name: name);
}
