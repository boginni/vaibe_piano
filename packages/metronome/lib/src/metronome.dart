import 'dart:async';

import 'metronome_tempo.dart';
import 'metronome_tick.dart';

class Metronome {
  // The clock counts the time gone by; another one is for tests.
  Metronome({Stopwatch? clock}) : _clock = clock ?? Stopwatch();

  final Stopwatch _clock;

  MetronomeTempo? _tempo;
  void Function(MetronomeTick tick)? _onTick;
  Completer<bool>? _counting;
  int _left = 0;
  Timer? _timer;
  int _tick = 0;
  Duration _at = Duration.zero;

  bool get running => _timer != null;

  void start(
    MetronomeTempo tempo, {
    required void Function(MetronomeTick tick) onTick,
  }) {
    stop();
    _begin(tempo, onTick);
  }

  // Ticks that many beats, then completes when the one after the last is due:
  // with true, or with false when it was stopped, or started anew, before.
  Future<bool> countIn(
    MetronomeTempo tempo, {
    required int beats,
    required void Function(MetronomeTick tick) onTick,
  }) {
    stop();
    if (beats <= 0) {
      return Future.value(true);
    }
    final counting = _counting = Completer<bool>();
    _left = beats;
    _begin(tempo.copyWith(ticksPerBeat: 1), onTick);
    return counting.future;
  }

  // From the next tick on.
  void update(MetronomeTempo tempo) {
    final previous = _tempo;
    if (!running || previous == null) {
      return;
    }
    if (_counting != null) {
      _tempo = tempo.copyWith(ticksPerBeat: 1);
    } else if (tempo.ticksPerBeat != previous.ticksPerBeat) {
      _begin(tempo, _onTick!);
      return;
    } else {
      _tempo = tempo;
    }
    if (tempo.bpm != previous.bpm) {
      _schedule(_at + _tempo!.tick);
    }
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _clock.stop();
    _onTick = null;
    final counting = _counting;
    _counting = null;
    counting?.complete(false);
  }

  void _begin(MetronomeTempo tempo, void Function(MetronomeTick tick) onTick) {
    _tempo = tempo;
    _onTick = onTick;
    _tick = 0;
    _at = Duration.zero;
    _clock
      ..reset()
      ..start();
    _sound();
  }

  void _sound() {
    final tempo = _tempo!;
    final counting = _counting;
    if (counting != null && _left == 0) {
      _counting = null;
      stop();
      counting.complete(true);
      return;
    }
    _tick %= tempo.ticksPerBar;
    final tick = MetronomeTick(
      beat: _tick ~/ tempo.ticksPerBeat,
      part: _tick % tempo.ticksPerBeat,
      left: counting == null ? null : _left--,
    );
    _tick++;
    _schedule(_at + tempo.tick);
    _onTick?.call(tick);
  }

  void _schedule(Duration at) {
    final delay = at - _clock.elapsed;
    _timer?.cancel();
    _timer = Timer(delay.isNegative ? Duration.zero : delay, () {
      final now = _clock.elapsed;
      _at = now - at > _tempo!.tick ? now : at;
      _sound();
    });
  }
}
