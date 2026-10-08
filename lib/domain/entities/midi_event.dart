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
