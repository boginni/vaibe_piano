import 'dart:math' as math;

import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/piano_control.dart';
import '../../domain/dto/entities/piano_range.dart';
import '../../domain/repositories/piano_repository.dart';
import '../datasources/soloud_keys_datasource.dart';

// On the hot path (event to sound): keep every method synchronous.
class PianoRepositoryImpl implements PianoRepository {
  PianoRepositoryImpl(this.keys);

  static const double _minCutoff = 150;
  static const double _maxCutoff = 16000;
  static const double _minResonance = 0.7;
  static const double _maxResonance = 6;
  static const double _bendRange = 2;

  final SoloudKeysDatasource keys;

  final Set<int> _held = {};
  final Set<int> _sustained = {};
  bool _pedalDown = false;

  @override
  void perform(MidiEvent event) {
    switch (event) {
      case NoteOn(:final note, :final velocity):
        if (!PianoRange.contains(note)) {
          return;
        }
        _held.add(note);
        _sustained.remove(note);
        keys.play(note, _volumeOf(velocity));
      case NoteOff(:final note):
        if (!_held.remove(note)) {
          return;
        }
        if (_pedalDown) {
          _sustained.add(note);
        } else {
          keys.release(note);
        }
      case SustainPedal(:final pressed):
        _pedalDown = pressed;
        if (!pressed) {
          _sustained.forEach(keys.release);
          _sustained.clear();
        }
      case ControlChange(:final control, :final value):
        _setControl(control, value.clamp(0.0, 1.0));
      case PitchBend(:final amount):
        keys.setPitchBend(_bendRange * amount.clamp(-1.0, 1.0));
    }
  }

  @override
  void releaseAll() {
    _held.forEach(keys.release);
    _sustained.forEach(keys.release);
    _held.clear();
    _sustained.clear();
    _pedalDown = false;
    keys.setPitchBend(0);
  }

  // Loudness is perceived roughly as a power of amplitude, so curve it.
  double _volumeOf(double velocity) =>
      0.08 + 0.92 * math.pow(velocity.clamp(0.0, 1.0), 1.6);

  void _setControl(PianoControl control, double amount) {
    switch (control) {
      case .volume:
        keys.setVolume(PianoControl.volumeGain(amount));
      case .cutoff:
        // Pitch is heard logarithmically, so sweep the filter that way too.
        keys.setCutoff(_minCutoff * math.pow(_maxCutoff / _minCutoff, amount));
      case .resonance:
        keys.setResonance(
          _minResonance * math.pow(_maxResonance / _minResonance, amount),
        );
      case .attack:
        keys.attackTime = Duration(
          milliseconds: (1500 * amount * amount).round(),
        );
      case .chorus:
        keys.setChorusMix(0.6 * amount);
      case .delay:
        keys.setEchoMix(0.5 * amount);
      case .reverb:
        keys.setReverbMix(0.5 * amount);
      case .modulation:
        keys.setVibrato(0.5 * amount);
    }
  }
}
