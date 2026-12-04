import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/metronome_sound.dart';
import 'package:vaibe_piano/src/domain/dto/entities/percussion.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_percussion_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/metronome_repository_impl.dart';

class _FakePercussion implements SoloudPercussionDatasource {
  final List<Percussion> hits = [];
  final List<double> volumes = [];

  @override
  void hit(Percussion voice, double volume) {
    hits.add(voice);
    volumes.add(volume);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakePercussion percussion;
  late MetronomeRepositoryImpl metronome;

  setUp(() {
    percussion = _FakePercussion();
    metronome = MetronomeRepositoryImpl(percussion);
  });

  List<List<Percussion>> bar(MetronomeSound sound, int beatsPerBar) {
    final settings = MetronomeSettingsEntity(
      sound: sound,
      beatsPerBar: beatsPerBar,
      volume: 1,
    );
    return [
      for (var step = 0; step < settings.stepsPerBar; step++)
        () {
          percussion.hits.clear();
          metronome.playStep(settings, step);
          return percussion.hits.toList();
        }(),
    ];
  }

  test('given a click in three '
      'when a bar plays '
      'then only its first beat is accented', () {
    expect(bar(.click, 3), [
      [Percussion.clickAccent],
      [Percussion.click],
      [Percussion.click],
    ]);
  });

  test('given half volume '
      'when the hi-hat plays '
      'then the accent is louder and both scale with the volume', () {
    const settings = MetronomeSettingsEntity(sound: .hiHat, volume: 0.5);
    metronome.playStep(settings, 0);
    metronome.playStep(settings, 1);

    expect(percussion.volumes[0], 0.5);
    expect(percussion.volumes[1], lessThan(0.5));
  });

  test('given the drum kit in four '
      'when a bar plays '
      'then kick and snare play under eighth-note hi-hats', () {
    expect(bar(.drumKit, 4), [
      [Percussion.hiHat, Percussion.kick],
      [Percussion.hiHat],
      [Percussion.hiHat, Percussion.snare],
      [Percussion.hiHat],
      [Percussion.hiHat, Percussion.kick],
      [Percussion.hiHat],
      [Percussion.hiHat, Percussion.snare],
      [Percussion.hiHat],
    ]);
  });

  test('given the drum kit in three '
      'when a bar plays '
      'then there is one kick and two snares', () {
    final hits = bar(.drumKit, 3).expand((hits) => hits);

    expect(hits.where((voice) => voice == Percussion.kick), hasLength(1));
    expect(hits.where((voice) => voice == Percussion.snare), hasLength(2));
  });

  test(
    'given the metronome running '
    'when it starts and stops '
    'then the downbeat sounds at once and nothing follows the stop',
    () async {
      final beats = <int>[];
      metronome.start(
        const MetronomeSettingsEntity(bpm: 240),
        onBeat: beats.add,
      );
      expect(beats, [0]);
      expect(percussion.hits, [Percussion.clickAccent]);

      metronome.stop();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(beats, [0]);
    },
  );
}
