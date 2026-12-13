import 'dart:math' as math;

import 'package:metronome/metronome.dart';

import 'metronome_rhythm_enum.dart';
import 'metronome_tick_sound_enum.dart';

class MetronomeSettingsEntity {
  const MetronomeSettingsEntity({
    this.bpm = 100,
    this.beatsPerBar = 4,
    this.tickSound = MetronomeTickSoundEnum.click,
    this.rhythm = MetronomeRhythmEnum.beats,
    this.accent = true,
    this.volume = 0.8,
    this.syncWithSong = false,
    this.clicksPerSongBeat = 1,
    this.countIn = 0,
  });

  static const int minBpm = 30;
  static const int maxBpm = 240;
  static const List<int> beatsPerBarOptions = [2, 3, 4, 5, 6, 7];
  static const List<int> clicksPerSongBeatOptions = [1, 2, 4, 8];
  static const List<int> countInOptions = [0, 1, 2, 3, 4, 5, 6, 7, 8];

  final int bpm;
  final int beatsPerBar;
  final MetronomeTickSoundEnum tickSound;
  final MetronomeRhythmEnum rhythm;

  /// Whether the first beat of a bar stands out.
  final bool accent;
  final double volume;

  /// Whether the song open sets the tempo, and its cursor the clicks.
  final bool syncWithSong;

  /// While it follows a song: at 4, each sixteenth note has a beat of its own.
  final int clicksPerSongBeat;

  /// The beats counted before a song starts.
  final int countIn;

  /// The drum kit's hi-hat plays eighths at least.
  int get ticksPerBeat => tickSound == MetronomeTickSoundEnum.drumKit
      ? math.max(2, rhythm.ticksPerBeat)
      : rhythm.ticksPerBeat;

  MetronomeTempo get tempo => MetronomeTempo(
    bpm: bpm.toDouble(),
    beatsPerBar: beatsPerBar,
    ticksPerBeat: ticksPerBeat,
  );

  MetronomeSettingsEntity at({required int bpm, required int beatsPerBar}) =>
      MetronomeSettingsEntity(
        bpm: bpm,
        beatsPerBar: beatsPerBar,
        tickSound: tickSound,
        rhythm: rhythm,
        accent: accent,
        volume: volume,
        syncWithSong: syncWithSong,
        clicksPerSongBeat: clicksPerSongBeat,
        countIn: countIn,
      );

  /// Each click a full beat, the bar as long as it was.
  MetronomeSettingsEntity get withClicksAsBeats => at(
    bpm: bpm * clicksPerSongBeat,
    beatsPerBar: beatsPerBar * clicksPerSongBeat,
  );

  MetronomeSettingsEntity copyWith({
    int? bpm,
    int? beatsPerBar,
    MetronomeTickSoundEnum? tickSound,
    MetronomeRhythmEnum? rhythm,
    bool? accent,
    double? volume,
    bool? syncWithSong,
    int? clicksPerSongBeat,
    int? countIn,
  }) {
    return MetronomeSettingsEntity(
      bpm: (bpm ?? this.bpm).clamp(minBpm, maxBpm),
      beatsPerBar: beatsPerBar ?? this.beatsPerBar,
      tickSound: tickSound ?? this.tickSound,
      rhythm: rhythm ?? this.rhythm,
      accent: accent ?? this.accent,
      volume: (volume ?? this.volume).clamp(0.0, 1.0),
      syncWithSong: syncWithSong ?? this.syncWithSong,
      clicksPerSongBeat: clicksPerSongBeat ?? this.clicksPerSongBeat,
      countIn: countIn ?? this.countIn,
    );
  }
}
