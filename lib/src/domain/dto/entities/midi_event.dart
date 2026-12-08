import 'sound_control_enum.dart';

sealed class MidiEvent {
  const MidiEvent();
}

class NoteOn extends MidiEvent {
  const NoteOn(this.note, this.velocity);

  final int note;

  // From 0.0 to 1.0.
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

  final SoundControlEnum control;

  // From 0.0 to 1.0.
  final double value;
}

class PitchBend extends MidiEvent {
  const PitchBend(this.amount);

  // From -1.0 (wheel fully down) to 1.0, 0.0 at rest.
  final double amount;
}
