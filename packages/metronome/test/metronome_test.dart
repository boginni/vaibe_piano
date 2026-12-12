import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metronome/metronome.dart';

void main() {
  const tempo = MetronomeTempo(bpm: 60, beatsPerBar: 3);

  (int, int) place(MetronomeTick tick) => (tick.beat, tick.part);

  void withMetronome(void Function(FakeAsync async, Metronome metronome) run) =>
      fakeAsync(
        (async) => run(
          async,
          Metronome(clock: async.getClock(DateTime(2026)).stopwatch()),
        ),
      );

  test('given a bar of three '
      'when it runs for four beats '
      'then it ticks at once and starts the bar over', () {
    withMetronome((async, metronome) {
      final ticks = <MetronomeTick>[];
      metronome.start(tempo, onTick: ticks.add);
      expect(ticks.map(place), [(0, 0)]);

      async.elapse(const Duration(seconds: 3));
      expect(ticks.map(place), [(0, 0), (1, 0), (2, 0), (0, 0)]);

      metronome.stop();
      async.elapse(const Duration(seconds: 3));
      expect(ticks, hasLength(4));
    });
  });

  test('given a count-in of three '
      'when it is waited for '
      'then it is over when the fourth beat is due', () {
    withMetronome((async, metronome) {
      final left = <int?>[];
      bool? done;
      metronome
          .countIn(tempo, beats: 3, onTick: (tick) => left.add(tick.left))
          .then((value) => done = value);

      async.elapse(const Duration(milliseconds: 2999));
      expect(left, [3, 2, 1]);
      expect(done, isNull);

      async.elapse(const Duration(milliseconds: 1));
      expect(done, isTrue);
      expect(left, hasLength(3));
      expect(metronome.running, isFalse);
    });
  });

  test('given a count-in '
      'when it is stopped on the way '
      'then whoever waits is told not to start', () {
    withMetronome((async, metronome) {
      bool? done;
      metronome
          .countIn(tempo, beats: 3, onTick: (_) {})
          .then((value) => done = value);
      async.elapse(const Duration(seconds: 1));
      metronome.stop();
      async.flushMicrotasks();
      expect(done, isFalse);
    });
  });

  test('given no beats to count '
      'when it is waited for '
      'then it is over at once, unheard', () async {
    expect(
      await Metronome().countIn(tempo, beats: 0, onTick: (_) => fail('heard')),
      isTrue,
    );
  });

  test('given it running '
      'when the tempo doubles '
      'then the next beat comes half as late', () {
    withMetronome((async, metronome) {
      var ticks = 0;
      metronome
        ..start(tempo, onTick: (_) => ticks++)
        ..update(tempo.copyWith(bpm: 120));
      async.elapse(const Duration(milliseconds: 500));
      expect(ticks, 2);
      metronome.stop();
    });
  });

  test('given eighth notes '
      'when a song goes from just before a bar to its first eighth '
      'then both are told, the place it stops at left for later', () {
    const eighths = MetronomeTempo(bpm: 60, beatsPerBar: 3, ticksPerBeat: 2);
    expect(MetronomeTick.between(eighths, from: 2.9, to: 4).map(place), [
      (0, 0),
      (0, 1),
    ]);
    expect(MetronomeTick.between(eighths, from: 4, to: 4.1).map(place), [
      (1, 0),
    ]);
  });

  test('given usual tempos '
      'when they are named '
      'then each has its Italian name', () {
    expect(TempoNameEnum.of(50), TempoNameEnum.largo);
    expect(TempoNameEnum.of(90), TempoNameEnum.andante);
    expect(TempoNameEnum.of(130), TempoNameEnum.allegro);
    expect(TempoNameEnum.of(240), TempoNameEnum.prestissimo);
  });
}
