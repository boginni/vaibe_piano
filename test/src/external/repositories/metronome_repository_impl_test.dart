import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:metronome/metronome.dart';
import 'package:vaibe_piano/src/external/stores/metronome_settings_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import 'package:vaibe_piano/src/external/datasources/metronome_settings_datasource.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome/percussion_enum.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_percussion_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/metronome_repository_impl.dart';

class _FakePercussion implements SoloudPercussionDatasource {
  final List<PercussionEnum> hits = [];
  final List<double> volumes = [];

  @override
  void hit(PercussionEnum voice, double volume) {
    hits.add(voice);
    volumes.add(volume);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettings implements MetronomeSettingsDatasource {
  Map<String, dynamic> saved = {};

  @override
  Future<Map<String, dynamic>> read() async => saved;

  @override
  Future<void> write(Map<String, dynamic> settings) async => saved = settings;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakePercussion percussion;
  late _FakeSettings datasource;
  late MetronomeRepositoryImpl metronome;

  setUp(() {
    percussion = _FakePercussion();
    metronome = MetronomeRepositoryImpl(
      percussion,
      datasource = _FakeSettings(),
      Metronome(),
      store: MetronomeSettingsStore(),
    );
  });

  List<List<PercussionEnum>> bar(
    MetronomeTickSoundEnum tickSound,
    int beatsPerBar, {
    MetronomeRhythmEnum rhythm = MetronomeRhythmEnum.beats,
  }) {
    final settings = MetronomeSettingsEntity(
      tickSound: tickSound,
      beatsPerBar: beatsPerBar,
      rhythm: rhythm,
      volume: 1,
    );
    return [
      for (var step = 0; step < settings.tempo.ticksPerBar; step++)
        () {
          percussion.hits.clear();
          unawaited(
            metronome.playTick(
              settings,
              MetronomeTick(
                beat: step ~/ settings.ticksPerBeat,
                part: step % settings.ticksPerBeat,
              ),
            ),
          );
          return percussion.hits.toList();
        }(),
    ];
  }

  test('given a click in three '
      'when a bar plays '
      'then only its first beat is accented', () {
    expect(bar(.click, 3), [
      [PercussionEnum.clickAccent],
      [PercussionEnum.click],
      [PercussionEnum.click],
    ]);
  });

  test('given half volume '
      'when the hi-hat plays '
      'then the accent is louder and both scale with the volume', () {
    const settings = MetronomeSettingsEntity(tickSound: .hiHat, volume: 0.5);
    metronome.playTick(settings, const MetronomeTick(beat: 0));
    metronome.playTick(settings, const MetronomeTick(beat: 1));

    expect(percussion.volumes[0], 0.5);
    expect(percussion.volumes[1], lessThan(0.5));
  });

  test('given the drum kit in four '
      'when a bar plays '
      'then kick and snare play under eighth-note hi-hats', () {
    expect(bar(.drumKit, 4), [
      [PercussionEnum.hiHat, PercussionEnum.kick],
      [PercussionEnum.hiHat],
      [PercussionEnum.hiHat, PercussionEnum.snare],
      [PercussionEnum.hiHat],
      [PercussionEnum.hiHat, PercussionEnum.kick],
      [PercussionEnum.hiHat],
      [PercussionEnum.hiHat, PercussionEnum.snare],
      [PercussionEnum.hiHat],
    ]);
  });

  test('given the drum kit in three '
      'when a bar plays '
      'then there is one kick and two snares', () {
    final hits = bar(.drumKit, 3).expand((hits) => hits);

    expect(hits.where((voice) => voice == PercussionEnum.kick), hasLength(1));
    expect(hits.where((voice) => voice == PercussionEnum.snare), hasLength(2));
  });

  test(
    'given the metronome running '
    'when it starts and stops '
    'then the downbeat sounds at once and nothing follows the stop',
    () async {
      final beats = <int>[];
      final watching = metronome.watchBeats().listen(
        (tickResult) => beats.add(tickResult.success.beat),
      );
      addTearDown(watching.cancel);
      await metronome.start(const MetronomeSettingsEntity(bpm: 240));
      expect(beats, [0]);
      expect(percussion.hits, [PercussionEnum.clickAccent]);

      await metronome.stop();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(beats, [0]);
    },
  );

  test('given swing '
      'when a beat plays '
      'then the middle of the triplet is silent', () {
    expect(bar(.click, 2, rhythm: .swing), [
      [PercussionEnum.clickAccent],
      <PercussionEnum>[],
      [PercussionEnum.click],
      [PercussionEnum.click],
      <PercussionEnum>[],
      [PercussionEnum.click],
    ]);
  });

  test('given the metronome set up by hand '
      'when it is saved and loaded '
      'then all of it comes back', () async {
    await metronome.save(
      const MetronomeSettingsEntity(
        bpm: 72,
        beatsPerBar: 3,
        rhythm: .triplets,
        accent: false,
        syncWithSong: true,
        countIn: 3,
      ),
    );
    final loaded = (await metronome.load()).success;

    expect((loaded.bpm, loaded.beatsPerBar, loaded.countIn), (72, 3, 3));
    expect(loaded.rhythm, MetronomeRhythmEnum.triplets);
    expect(loaded.accent, isFalse);
    expect(loaded.syncWithSong, isTrue);
    expect(datasource.saved, isNotEmpty);
  });
}
