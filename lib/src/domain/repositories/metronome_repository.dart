import '../dto/entities/metronome_settings_entity.dart';

abstract interface class MetronomeRepository {
  void start(
    MetronomeSettingsEntity settings, {
    required void Function(int beat) onBeat,
  });

  void update(MetronomeSettingsEntity settings);

  void stop();

  // One step of the bar, sounded now: for a clock other than the
  // metronome's own (a song being followed).
  void playStep(MetronomeSettingsEntity settings, int step);
}
