import 'dart:math' as math;

import '../../domain/dto/entities/instrument_view/piano_key_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/sound/sound_control_enum.dart';
import '../datasources/soloud_keys_datasource.dart';

/// One channel's keys down, pedal and controls: the rules of what sounds.
class SynthChannelPlayer {
  SynthChannelPlayer(this.keys);

  static const double _minCutoff = 150;
  static const double _maxCutoff = 16000;
  static const double _minResonance = 0.7;
  static const double _maxResonance = 6;
  static const double _topResonance = 20;
  static const double _bendRange = 2;
  static const double _evenTouch = 100 / 127;

  final SoloudKeysChannel keys;

  final Set<int> _held = {};
  final Set<int> _sustained = {};
  bool _pedalDown = false;
  double _touch = 1;

  void perform(MidiEvent event) {
    switch (event) {
      case NoteOnEvent(:final note, :final velocity):
        if (PianoKeyEntity(note).isOnPiano == false) {
          return;
        }

        _held.add(note);
        _sustained.remove(note);
        keys.play(note, _volumeOf(velocity));
      case NoteOffEvent(:final note):
        final wasHeld = _held.remove(note);

        if (wasHeld == false) {
          return;
        }

        if (_pedalDown) {
          _sustained.add(note);
        } else {
          keys.release(note);
        }

      case SustainPedalEvent(:final pressed):
        _pedalDown = pressed;

        if (pressed == false) {
          _sustained.forEach(keys.release);

          _sustained.clear();
        }

      case ControlChangeEvent(:final control, value: final controlValue):
        _setControl(control, controlValue.clamp(0.0, control.max));
      case PitchBendEvent(:final amount):
        keys.setPitchBend(_bendRange * amount.clamp(-1.0, 1.0));
      case ControllerChangeEvent() || ProgramChangeEvent():
        break;
    }
  }

  void releaseAll() {
    _held.forEach(keys.release);

    _sustained.forEach(keys.release);

    _held.clear();

    _sustained.clear();
    _pedalDown = false;
    keys.setPitchBend(0);
  }

  double _volumeOf(double velocity) {
    final touched =
        _evenTouch + _touch * (velocity.clamp(0.0, 1.0) - _evenTouch);

    return 0.08 + 0.92 * math.pow(touched, 1.6);
  }

  void _setControl(SoundControlEnum control, double amount) {
    switch (control) {
      case .volume:
        keys.setVolume(SoundControlEnum.volumeGain(amount));
      case .velocity:
        _touch = amount;
      case .cutoff:
        keys.setCutoff(_minCutoff * math.pow(_maxCutoff / _minCutoff, amount));
      case .resonance:
        keys.setResonance(
          amount <= 1
              ? _minResonance * math.pow(_maxResonance / _minResonance, amount)
              : _maxResonance *
                    math.pow(_topResonance / _maxResonance, amount - 1),
        );
      case .attack:
        keys.attackTime = Duration(
          milliseconds: (1500 * amount * amount).round(),
        );
      case .release:
        keys.releaseScale = amount;
      case .chorus:
        keys.setChorusMix(0.6 * amount);
      case .delay:
        keys.setEchoMix(0.5 * amount);
      case .reverb:
        final beyond = math.max(0.0, amount - 1);

        keys
          ..setReverbMix(0.5 * amount)
          ..setReverbRoom(size: 0.75 + 0.23 * beyond, damp: 0.5 - 0.3 * beyond);
      case .modulation:
        keys.setVibrato(0.5 * amount);
    }
  }
}
