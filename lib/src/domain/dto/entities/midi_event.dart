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

/// A controller the app gives no meaning to: a button, or another pedal.
class ControllerChangeEvent extends MidiEvent {
  const ControllerChangeEvent(this.number, this.value, {this.channel = 0})
    : assert(value >= 0 && value <= 127, 'A controller is from 0 to 127');

  final int number;

  final int value;

  /// 0 to 15.
  final int channel;
}

/// A sound picked on the keyboard itself.
class ProgramChangeEvent extends MidiEvent {
  const ProgramChangeEvent(this.program, {this.channel = 0});

  final int program;

  /// 0 to 15: a keyboard's parts (a layer, the left hand) each have their
  /// own, and their own bank.
  final int channel;
}
