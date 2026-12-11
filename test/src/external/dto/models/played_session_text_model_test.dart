import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_session_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/played_session_text_model.dart';

void main() {
  test('given a B3 played while B3 and B4 were heard '
      'when written as text '
      'then it lists the note, then each reading with all its pitches', () {
    final text = PlayedSessionTextModel.toText(
      const PlayedSessionEntity(
        title: 'Minuet',
        description: 'Tempo: 90 BPM, 3 beats a bar.',
        expected: [PlayedNoteEntity(note: 59, start: 0.5, end: 1.5)],
        notes: [PlayedNoteEntity(note: 59, start: 0.5, end: 1.25)],
        heard: [
          (
            0.75,
            [
              HeardPitchEntity(frequency: 246.4, note: 59, cents: -3.4),
              HeardPitchEntity(frequency: 494.9, note: 71, cents: 2.6),
            ],
          ),
        ],
      ),
    );

    expect(text, contains('Vaibe Piano, Minuet'));
    expect(text, contains('Tempo: 90 BPM, 3 beats a bar.'));
    expect(text, contains('Notes of the song to play'));
    expect(text, contains('0.500-1.500: B3'));
    expect(text, contains('0.500-1.250: B3'));
    expect(text, contains('0.750: B3 -3 246.4 Hz, B4 +3 494.9 Hz'));
  });
}
