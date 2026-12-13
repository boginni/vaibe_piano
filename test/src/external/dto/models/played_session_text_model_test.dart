import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_session_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/played_session_text_model.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';

void main() {
  test('given a B3 played while B3 and B4 were heard '
      'when written as text '
      'then it lists the note, then each reading with all its pitches', () {
    final text = const PlayedSessionTextModel(
      PlayedSessionEntity(
        title: 'Minuet',
        description: 'Tempo: 90 BPM, 3 beats a bar.',
        expected: [PlayedNoteEntity(note: 59, start: 0.5, end: 1.5)],
        notes: [PlayedNoteEntity(note: 59, start: 0.5, end: 1.25)],
        heard: [
          HeardPitchesRecord(
            quarters: 0.75,
            pitches: [
              HeardPitchEntity(
                frequency: 246.4,
              ),
              HeardPitchEntity(
                frequency: 494.9,
              ),
            ],
          ),
        ],
      ),
    ).toText();

    expect(text, contains('Vaibe Piano, Minuet'));
    expect(text, contains('Tempo: 90 BPM, 3 beats a bar.'));
    expect(text, contains('Notes of the song to play'));
    expect(text, contains('0.500-1.500: B3'));
    expect(text, contains('0.500-1.250: B3'));
    expect(text, contains('0.750: B3 -4 246.4 Hz, B4 +4 494.9 Hz'));
  });
}
