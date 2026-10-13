import 'piano_control.dart';

/// Something the player did on a keyboard, whichever keyboard that is.
sealed class MidiEvent {
  const MidiEvent();
}

class NoteOn extends MidiEvent {
  const NoteOn(this.note, this.velocity);

  /// MIDI note number, 60 is middle C.
  final int note;

  /// Strike strength from 0.0 to 1.0.
  final double velocity;
}

class NoteOff extends MidiEvent {
  const NoteOff(this.note);

  final int note;
}

class SustainPedal extends MidiEvent {
  const SustainPedal({required this.pressed});

  final bool pressed;
}

class ControlChange extends MidiEvent {
  const ControlChange(this.control, this.value);

  final PianoControl control;

  /// Knob position from 0.0 to 1.0.
  final double value;
}

class PitchBend extends MidiEvent {
  const PitchBend(this.amount);

  /// Wheel position from -1.0 (fully down) to 1.0 (fully up), 0.0 at rest.
  final double amount;
}
