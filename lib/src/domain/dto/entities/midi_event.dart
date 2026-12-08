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
