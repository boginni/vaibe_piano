import '../../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';

class MetronomeSettingsModel extends MetronomeSettingsEntity {
  const MetronomeSettingsModel({
    super.bpm,
    super.beatsPerBar,
    super.tickSound,
    super.rhythm,
    super.accent,
    super.volume,
    super.syncWithSong,
    super.clicksPerSongBeat,
    super.countIn,
  });

  factory MetronomeSettingsModel.fromJson(Map<String, dynamic> json) {
    const defaults = MetronomeSettingsEntity();
    final volume = json['volume'] as num? ?? defaults.volume;

    return MetronomeSettingsModel(
      bpm: (json['bpm'] as int? ?? defaults.bpm).clamp(
        MetronomeSettingsEntity.minBpm,
        MetronomeSettingsEntity.maxBpm,
      ),
      beatsPerBar:
          _optionOrNull(
            json['beats_per_bar'],
            MetronomeSettingsEntity.beatsPerBarOptions,
          ) ??
          defaults.beatsPerBar,
      tickSound:
          MetronomeTickSoundEnum.values.asNameMap()[json['tick_sound']] ??
          defaults.tickSound,
      rhythm:
          MetronomeRhythmEnum.values.asNameMap()[json['rhythm']] ??
          defaults.rhythm,
      accent: json['accent'] as bool? ?? defaults.accent,
      volume: volume.toDouble().clamp(0.0, 1.0),
      syncWithSong: json['sync_with_song'] as bool? ?? defaults.syncWithSong,
      clicksPerSongBeat:
          _optionOrNull(
            json['clicks_per_song_beat'],
            MetronomeSettingsEntity.clicksPerSongBeatOptions,
          ) ??
          defaults.clicksPerSongBeat,
      countIn:
          _optionOrNull(
            json['count_in'],
            MetronomeSettingsEntity.countInOptions,
          ) ??
          defaults.countIn,
    );
  }

  static int? _optionOrNull(Object? savedValue, List<int> options) {
    final isOption = savedValue is int && options.contains(savedValue);

    return isOption ? savedValue : null;
  }

  static Map<String, dynamic> toJson(MetronomeSettingsEntity settings) => {
    'bpm': settings.bpm,
    'beats_per_bar': settings.beatsPerBar,
    'tick_sound': settings.tickSound.name,
    'rhythm': settings.rhythm.name,
    'accent': settings.accent,
    'volume': settings.volume,
    'sync_with_song': settings.syncWithSong,
    'clicks_per_song_beat': settings.clicksPerSongBeat,
    'count_in': settings.countIn,
  };
}
