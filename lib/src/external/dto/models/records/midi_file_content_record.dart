import 'midi_file_note_record.dart';

final class MidiFileContentRecord {
  const MidiFileContentRecord({
    required this.ticksPerQuarter,
    required this.microsecondsPerQuarter,
    required this.beats,
    required this.beatType,
    required this.fifths,
    required this.trackNames,
    required this.notes,
  });

  final int ticksPerQuarter;
  final int microsecondsPerQuarter;
  final int beats;
  final int beatType;
  final int fifths;
  final List<String> trackNames;
  final List<MidiFileNoteRecord> notes;
}
