import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/domain/entities/metronome_sound.dart';
import 'package:vaibe_piano/domain/entities/percussion.dart';
import 'package:vaibe_piano/domain/repositories/percussion_repository.dart';
import 'package:vaibe_piano/domain/usecases/play_metronome_step.dart';

class _FakePercussion implements PercussionRepository {
  final List<Percussion> hits = [];
  final List<double> volumes = [];

  @override
  void hit(Percussion voice, double volume) {
    hits.add(voice);
    volumes.add(volume);
  }
}

void main() {
  late _FakePercussion percussion;
  late PlayMetronomeStep play;

  setUp(() {
    percussion = _FakePercussion();
    play = PlayMetronomeStep(percussion);
  });

  /// The voices struck on each step of one bar.
  List<List<Percussion>> bar(MetronomeSound sound, int beatsPerBar) => [
    for (var step = 0; step < beatsPerBar * sound.stepsPerBeat; step++)
      () {
        percussion.hits.clear();
        play(sound: sound, step: step, beatsPerBar: beatsPerBar);
        return percussion.hits.toList();
      }(),
  ];

  test('accents only the first beat of the bar', () {
    expect(bar(.click, 3), [
      [Percussion.clickAccent],
      [Percussion.click],
      [Percussion.click],
    ]);
  });

  test('plays the accent louder and scales with the volume', () {
    play(sound: .hiHat, step: 0, beatsPerBar: 4, volume: 0.5);
    play(sound: .hiHat, step: 1, beatsPerBar: 4, volume: 0.5);

    expect(percussion.volumes[0], 0.5);
    expect(percussion.volumes[1], lessThan(0.5));
  });

  test('drum kit plays kick and snare under eighth-note hi-hats', () {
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

  test('drum kit plays one kick per bar in three', () {
    final kicks = bar(.drumKit, 3).expand((hits) => hits);

    expect(kicks.where((voice) => voice == Percussion.kick), hasLength(1));
    expect(kicks.where((voice) => voice == Percussion.snare), hasLength(2));
  });
}
