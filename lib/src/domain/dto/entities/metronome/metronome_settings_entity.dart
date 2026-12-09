import 'metronome_tick_sound_enum.dart';

class MetronomeSettingsEntity {
  const MetronomeSettingsEntity({
    this.bpm = 100,
    this.beatsPerBar = 4,
    this.tickSound = MetronomeTickSoundEnum.click,
    this.volume = 0.8,
  });

  static const int minBpm = 30;
  static const int maxBpm = 240;
  static const List<int> beatsPerBarOptions = [2, 3, 4, 5, 6, 7];

  final int bpm;
  final int beatsPerBar;
  final MetronomeTickSoundEnum tickSound;
  final double volume;

  int get stepsPerBar => beatsPerBar * tickSound.stepsPerBeat;

  Duration get stepInterval => Duration(
    microseconds:
        (Duration.microsecondsPerMinute / (bpm * tickSound.stepsPerBeat))
            .round(),
  );

  MetronomeSettingsEntity copyWith({
    int? bpm,
    int? beatsPerBar,
    MetronomeTickSoundEnum? tickSound,
    double? volume,
  }) {
    return MetronomeSettingsEntity(
      bpm: (bpm ?? this.bpm).clamp(minBpm, maxBpm),
      beatsPerBar: beatsPerBar ?? this.beatsPerBar,
      tickSound: tickSound ?? this.tickSound,
      volume: (volume ?? this.volume).clamp(0.0, 1.0),
    );
  }
}
