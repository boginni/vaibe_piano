import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/metronome_sound.dart';
import '../../domain/usecases/play_metronome_step.dart';

class MetronomeController extends ChangeNotifier {
  MetronomeController({required this._playMetronomeStep});

  static const int minBpm = 30;
  static const int maxBpm = 240;
  static const List<int> beatsPerBarOptions = [2, 3, 4, 5, 6, 7];

  final PlayMetronomeStep _playMetronomeStep;

  final Stopwatch _clock = Stopwatch();
  Timer? _timer;
  int _step = 0;

  /// When the step that last sounded was due, on [_clock].
  Duration _stepAt = Duration.zero;

  int bpm = 100;
  int beatsPerBar = 4;
  MetronomeSound sound = .click;
  double volume = 0.8;

  /// The beat of the bar that last sounded, or null while stopped.
  int? currentBeat;

  bool get isRunning => _timer != null;

  Duration get _stepInterval => Duration(
    microseconds: (Duration.microsecondsPerMinute / (bpm * sound.stepsPerBeat))
        .round(),
  );

  /// Starts from the top of the bar, restarting if already running.
  void start() {
    _step = 0;
    _stepAt = Duration.zero;
    _clock
      ..reset()
      ..start();
    _tick();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _clock.stop();
    currentBeat = null;
    notifyListeners();
  }

  void toggle() => isRunning ? stop() : start();

  void setBpm(int value) {
    final clamped = value.clamp(minBpm, maxBpm);
    if (clamped == bpm) return;
    bpm = clamped;
    // Apply the new tempo to the beat in flight, not only the one after it.
    if (isRunning) _schedule(_stepAt + _stepInterval);
    notifyListeners();
  }

  void setBeatsPerBar(int value) {
    beatsPerBar = value;
    notifyListeners();
  }

  void setSound(MetronomeSound value) {
    if (value == sound) return;
    sound = value;
    // Sounds differ in steps per beat, so the position can't carry over.
    isRunning ? start() : notifyListeners();
  }

  void setVolume(double value) {
    volume = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  void _tick() {
    final stepsPerBeat = sound.stepsPerBeat;
    // The bar may have been shortened since the last step.
    _step %= beatsPerBar * stepsPerBeat;
    _playMetronomeStep(
      sound: sound,
      step: _step,
      beatsPerBar: beatsPerBar,
      volume: volume,
    );
    _schedule(_stepAt + _stepInterval);
    if (_step % stepsPerBeat == 0) {
      currentBeat = _step ~/ stepsPerBeat;
      notifyListeners();
    }
    _step++;
  }

  /// Timers fire a little late, so each step is aimed at its ideal time
  /// [at] rather than an interval after the previous one actually fired;
  /// otherwise the lateness would add up and the tempo would drag.
  void _schedule(Duration at) {
    final delay = at - _clock.elapsed;
    _timer?.cancel();
    _timer = Timer(delay.isNegative ? Duration.zero : delay, () {
      // After a stall (say, system suspend) pick up from now instead of
      // rushing through the missed steps.
      final now = _clock.elapsed;
      _stepAt = now - at > _stepInterval ? now : at;
      _tick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
