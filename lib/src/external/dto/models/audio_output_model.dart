import '../../../domain/dto/entities/devices/audio_output_entity.dart';

abstract final class AudioOutputModel {
  static AudioOutputEntity? fromSavedName(String? name) =>
      name == null ? null : AudioOutputEntity(id: -1, name: name);
}
