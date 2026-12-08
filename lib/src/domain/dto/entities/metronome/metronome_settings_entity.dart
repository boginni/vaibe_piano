import 'metronome_sound_enum.dart';

class MetronomeSettingsEntity {
  const MetronomeSettingsEntity({
    this.bpm = 100,
    this.beatsPerBar = 4,
    this.sound = MetronomeSoundEnum.click,
    this.volume = 0.8,
  });

  static const int minBpm = 30;
  static const int maxBpm = 240;
  static const List<int> beatsPerBarOptions = [2, 3, 4, 5, 6, 7];

  final int bpm;
  final int beatsPerBar;
  final MetronomeSoundEnum sound;
  final double volume;

  int get stepsPerBar => beatsPerBar * sound.stepsPerBeat;

  Duration get stepInterval => Duration(
    microseconds: (Duration.microsecondsPerMinute / (bpm * sound.stepsPerBeat))
        .round(),
  );

  MetronomeSettingsEntity copyWith({
    int? bpm,
    int? beatsPerBar,
    MetronomeSoundEnum? sound,
    double? volume,
  }) {
    return MetronomeSettingsEntity(
      bpm: (bpm ?? this.bpm).clamp(minBpm, maxBpm),
      beatsPerBar: beatsPerBar ?? this.beatsPerBar,
      sound: sound ?? this.sound,
      volume: (volume ?? this.volume).clamp(0.0, 1.0),
    );
  }
}
