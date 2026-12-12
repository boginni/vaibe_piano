import 'sound/sound_control_enum.dart';

sealed class MidiEvent {
  const MidiEvent();
}

class NoteOn extends MidiEvent {
  const NoteOn(this.note, this.velocity);

  final int note;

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

  final double value;
}

class PitchBend extends MidiEvent {
  const PitchBend(this.amount);

  final double amount;
}

// A controller the app gives no meaning to: a button, or another pedal.
class ControllerChange extends MidiEvent {
  const ControllerChange(this.number, this.value);

  final int number;

  // 0 to 127.
  final int value;
}

// A sound picked on the keyboard itself.
class ProgramChange extends MidiEvent {
  const ProgramChange(this.program);

  final int program;
}
