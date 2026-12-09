import 'dart:async';

import '../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../domain/dto/entities/metronome/percussion_enum.dart';
import '../../domain/repositories/metronome_repository.dart';
import '../datasources/soloud_percussion_datasource.dart';

class MetronomeRepositoryImpl implements MetronomeRepository {
  MetronomeRepositoryImpl(this.percussion);

  static const double _accent = 1.0;
  static const double _normal = 0.6;

  final SoloudPercussionDatasource percussion;

  final Stopwatch _clock = Stopwatch();
  MetronomeSettingsEntity _settings = const MetronomeSettingsEntity();
  void Function(int beat)? _onBeat;
  Timer? _timer;
  int _step = 0;

  Duration _stepAt = Duration.zero;

  bool get _running => _timer != null;

  @override
  void start(
    MetronomeSettingsEntity settings, {
    required void Function(int beat) onBeat,
  }) {
    _settings = settings;
    _onBeat = onBeat;
    _restart();
  }

  @override
  void update(MetronomeSettingsEntity settings) {
    final previous = _settings;
    _settings = settings;
    if (!_running) {
      return;
    }
    if (settings.tickSound != previous.tickSound) {
      _restart();
    } else if (settings.bpm != previous.bpm) {
      _schedule(_stepAt + settings.stepInterval);
    }
  }

  @override
  void stop() {
    _timer?.cancel();
    _timer = null;
    _clock.stop();
    _onBeat = null;
  }

  @override
  void playStep(MetronomeSettingsEntity settings, int step) {
    final sound = settings.tickSound;
    final beat = step ~/ sound.stepsPerBeat;
    final onBeat = step % sound.stepsPerBeat == 0;
    final downbeat = onBeat && beat == 0;

    void hit(PercussionEnum voice, double level) =>
        percussion.hit(voice, level * settings.volume);

    switch (sound) {
      case MetronomeTickSoundEnum.click:
        downbeat ? hit(.clickAccent, _accent) : hit(.click, _normal);
      case MetronomeTickSoundEnum.woodblock:
        downbeat ? hit(.woodblockAccent, _accent) : hit(.woodblock, _normal);
      case MetronomeTickSoundEnum.cowbell:
        downbeat ? hit(.cowbellAccent, _accent) : hit(.cowbell, _normal);
      case MetronomeTickSoundEnum.hiHat:
        hit(.hiHat, downbeat ? _accent : _normal);
      case MetronomeTickSoundEnum.drumKit:
        hit(.hiHat, onBeat ? 0.55 : 0.3);
        if (!onBeat) {
          return;
        }
        final backbeat = beat.isOdd || (settings.beatsPerBar == 3 && beat != 0);
        backbeat ? hit(.snare, 0.8) : hit(.kick, _accent);
    }
  }

  void _restart() {
    _step = 0;
    _stepAt = Duration.zero;
    _clock
      ..reset()
      ..start();
    _tick();
  }

  void _tick() {
    final settings = _settings;
    _step %= settings.stepsPerBar;
    playStep(settings, _step);
    _schedule(_stepAt + settings.stepInterval);
    if (_step % settings.tickSound.stepsPerBeat == 0) {
      _onBeat?.call(_step ~/ settings.tickSound.stepsPerBeat);
    }
    _step++;
  }

  void _schedule(Duration at) {
    final delay = at - _clock.elapsed;
    _timer?.cancel();
    _timer = Timer(delay.isNegative ? Duration.zero : delay, () {
      final now = _clock.elapsed;
      _stepAt = now - at > _settings.stepInterval ? now : at;
      _tick();
    });
  }
}
