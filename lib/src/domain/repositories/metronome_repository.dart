import '../dto/entities/metronome/metronome_settings_entity.dart';

abstract interface class MetronomeRepository {
  void start(
    MetronomeSettingsEntity settings, {
    required void Function(int beat) onBeat,
  });

  void update(MetronomeSettingsEntity settings);

  void stop();

  void playStep(MetronomeSettingsEntity settings, int step);
}
