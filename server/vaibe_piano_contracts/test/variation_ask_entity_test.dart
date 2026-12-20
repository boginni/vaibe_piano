import 'package:test/test.dart';
import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

void main() {
  test(
    'given a variation request when sent as json then it reads back the same',
    () {
      const ask = VariationAskEntity(
        title: 'Minuet',
        beatsPerBar: 3,
        sharps: 1,
        direction: VariationDirectionEnum.simpler,
        notes: [
          SongNoteEntity(
            startQuarters: 0,
            lengthQuarters: 1.5,
            pitch: 67,
            hand: SongHandEnum.right,
          ),
        ],
      );

      final readBack = VariationAskEntity.fromJson(ask.toJson());

      expect(readBack.toJson(), ask.toJson());
    },
  );

  test('given a note off the piano when checked then it is not playable', () {
    const note = SongNoteEntity(
      startQuarters: 0,
      lengthQuarters: 1,
      pitch: 120,
      hand: SongHandEnum.right,
    );

    expect(note.isPlayable, isFalse);
  });
}
