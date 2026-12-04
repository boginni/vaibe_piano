import '../dto/entities/midi_event.dart';

abstract interface class PianoRepository {
  void perform(MidiEvent event);

  // Every held and sustained note, the pedal and the pitch bend.
  void releaseAll();
}
