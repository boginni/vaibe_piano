import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/metronome_settings_model.dart';

void main() {
  test('given settings saved '
      'when they are read again '
      'then they are the same', () {
    final saved = MetronomeSettingsModel.toJson(
      const MetronomeSettingsEntity(
        bpm: 72,
        beatsPerBar: 3,
        tickSound: MetronomeTickSoundEnum.drumKit,
        rhythm: MetronomeRhythmEnum.eighths,
        accent: false,
        volume: 0.5,
        syncWithSong: true,
        clicksPerSongBeat: 4,
        countIn: 2,
      ),
    );

    expect(
      MetronomeSettingsModel.toJson(MetronomeSettingsModel.fromJson(saved)),
      saved,
    );
  });

  test('given nothing saved, or values there are no options for '
      'when they are read '
      'then the defaults are used, and the numbers kept in range', () {
    const defaults = MetronomeSettingsEntity();

    expect(
      MetronomeSettingsModel.toJson(MetronomeSettingsModel.fromJson(const {})),
      MetronomeSettingsModel.toJson(defaults),
    );

    final settings = MetronomeSettingsModel.fromJson(const {
      'bpm': 900,
      'beats_per_bar': 99,
      'volume': 3,
      'clicks_per_song_beat': 3,
      'count_in': -1,
    });

    expect(settings.bpm, MetronomeSettingsEntity.maxBpm);
    expect(settings.beatsPerBar, defaults.beatsPerBar);
    expect(settings.volume, 1);
    expect(settings.clicksPerSongBeat, defaults.clicksPerSongBeat);
    expect(settings.countIn, defaults.countIn);
  });
}
