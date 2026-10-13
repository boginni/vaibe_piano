import '../entities/midi_event.dart';
import '../entities/piano_range.dart';
import '../repositories/sound_repository.dart';

/// Turns player events into sound, applying sustain pedal rules: a key
/// released while the pedal is down keeps ringing until the pedal lifts.
class PerformMidiEvent {
  PerformMidiEvent(this._sound);

  final SoundRepository _sound;

  final Set<int> _held = {};
  final Set<int> _sustained = {};
  bool _pedalDown = false;

  void call(MidiEvent event) {
    switch (event) {
      case NoteOn(:final note, :final velocity):
        if (!PianoRange.contains(note)) return;
        _held.add(note);
        _sustained.remove(note);
        _sound.noteOn(note, velocity);
      case NoteOff(:final note):
        if (!_held.remove(note)) return;
        if (_pedalDown) {
          _sustained.add(note);
        } else {
          _sound.noteOff(note);
        }
      case SustainPedal(:final pressed):
        _pedalDown = pressed;
        if (!pressed) {
          _sustained.forEach(_sound.noteOff);
          _sustained.clear();
        }
      case ControlChange(:final control, :final value):
        _sound.setControl(control, value);
      case PitchBend(:final amount):
        _sound.setPitchBend(amount);
    }
  }
}
