import '../../domain/dto/entities/metronome/metronome_settings_entity.dart';

class MetronomeSettingsStore {
  MetronomeSettingsEntity playing = const MetronomeSettingsEntity();
  MetronomeSettingsEntity? unsaved;
}
