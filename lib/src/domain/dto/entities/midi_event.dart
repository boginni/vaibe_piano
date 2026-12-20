import 'sound/sound_control_enum.dart';

sealed class MidiEvent {
  const MidiEvent();
}

class NoteOnEvent extends MidiEvent {
  const NoteOnEvent(this.note, this.velocity)
    : assert(velocity >= 0 && velocity <= 1, 'A velocity is from 0 to 1');

  final int note;

  final double velocity;
}

class NoteOffEvent extends MidiEvent {
  const NoteOffEvent(this.note);

  final int note;
}

class SustainPedalEvent extends MidiEvent {
  const SustainPedalEvent({required this.pressed});

  final bool pressed;
}

class ControlChangeEvent extends MidiEvent {
  const ControlChangeEvent(this.control, this.value);

  final SoundControlEnum control;

  final double value;
}

class PitchBendEvent extends MidiEvent {
  const PitchBendEvent(this.amount)
    : assert(amount >= -1 && amount <= 1, 'A bend is from -1 to 1');

  final double amount;
}

class ControllerChangeEvent extends MidiEvent {
  const ControllerChangeEvent(this.number, this.value, {this.channel = 0})
    : assert(value >= 0 && value <= 127, 'A controller is from 0 to 127');

  final int number;

  final int value;

  /// The [MidiEvent]'s channel, from 0 to 15.
  final int channel;
}

class ProgramChangeEvent extends MidiEvent {
  const ProgramChangeEvent(this.program, {this.channel = 0});

  final int program;

  /// The [ProgramChangeEvent]'s channel, 0 to 15; a keyboard part has its own.
  final int channel;
}
