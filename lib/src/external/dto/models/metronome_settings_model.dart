import '../../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';

abstract final class MetronomeSettingsModel {
  static MetronomeSettingsEntity fromJson(Map<String, dynamic> json) =>
      const MetronomeSettingsEntity().copyWith(
        bpm: json['bpm'] as int?,
        beatsPerBar: _optionOrNull(
          json['beats_per_bar'],
          MetronomeSettingsEntity.beatsPerBarOptions,
        ),
        tickSound: MetronomeTickSoundEnum.values
            .asNameMap()[json['tick_sound']],
        rhythm: MetronomeRhythmEnum.values.asNameMap()[json['rhythm']],
        accent: json['accent'] as bool?,
        volume: (json['volume'] as num?)?.toDouble(),
        syncWithSong: json['sync_with_song'] as bool?,
        countIn: _optionOrNull(
          json['count_in'],
          MetronomeSettingsEntity.countInOptions,
        ),
      );

  static int? _optionOrNull(Object? value, List<int> options) =>
      value is int && options.contains(value) ? value : null;

  static Map<String, dynamic> toJson(MetronomeSettingsEntity settings) => {
    'bpm': settings.bpm,
    'beats_per_bar': settings.beatsPerBar,
    'tick_sound': settings.tickSound.name,
    'rhythm': settings.rhythm.name,
    'accent': settings.accent,
    'volume': settings.volume,
    'sync_with_song': settings.syncWithSong,
    'count_in': settings.countIn,
  };
}
