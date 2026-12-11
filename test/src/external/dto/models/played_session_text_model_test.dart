import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/blank_sheet/played_session_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/instrument_view_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/played_session_text_model.dart';

void main() {
  test('given a B3 played while B3 and B4 were heard '
      'when written as text '
      'then it lists the note, then each reading with all its pitches', () {
    final text = PlayedSessionTextModel.toText(
      const PlayedSessionEntity(
        instrument: InstrumentViewEnum.violin,
        bpm: 90,
        beatsPerBar: 3,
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

    expect(text, contains('Instrument shown: violin. Tempo: 90 BPM, 3 beats'));
    expect(text, contains('0.500-1.250: B3'));
    expect(text, contains('0.750: B3 -3 246.4 Hz, B4 +3 494.9 Hz'));
  });
}
