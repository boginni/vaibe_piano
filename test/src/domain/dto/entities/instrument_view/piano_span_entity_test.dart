import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/piano_span_entity.dart';

void main() {
  test('given the whole piano '
      'when it is asked about '
      'then it is 52 white keys, from A0 to C8', () {
    expect(PianoSpanEntity.full.whiteCount, 52);
    expect(PianoSpanEntity.full.isFull, isTrue);
  });

  test('given two octaves and a key '
      'when centred on middle C, or past either end '
      'then it has 15 white keys, kept on the piano', () {
    final middle = PianoSpanEntity.around(60, whites: 15);

    expect(middle.whiteCount, 15);
    expect(middle.contains(60), isTrue);
    expect(middle, const PianoSpanEntity(48, 72));

    expect(PianoSpanEntity.around(21, whites: 15).lowest, 21);
    expect(PianoSpanEntity.around(108, whites: 15).highest, 108);
    expect(PianoSpanEntity.around(61, whites: 15), middle);
  });

  test('given a span '
      'when it is moved '
      'then it keeps its keys, and stops at the ends of the piano', () {
    final middle = PianoSpanEntity.around(60, whites: 15);

    expect(middle.movedBy(7), const PianoSpanEntity(60, 84));
    expect(middle.movedBy(-100).lowest, 21);
    expect(middle.movedBy(-100).whiteCount, 15);
    expect(middle.movedBy(100).highest, 108);
  });

  test('given a span '
      'when notes to play are in it, above it, below it or too far apart '
      'then it stays, moves just enough, or centres on them', () {
    final middle = PianoSpanEntity.around(60, whites: 15);

    expect(middle.following([60, 64, 67]), same(middle));
    expect(middle.following(const []), same(middle));

    final up = middle.following([76]);
    expect(up.highest, 76);
    expect(up.whiteCount, 15);

    final down = middle.following([45]);
    expect(down.lowest, 45);

    final sharp = middle.following([73]);
    expect(sharp.contains(73), isTrue);

    final apart = middle.following([36, 96]);
    expect(apart.whiteCount, 15);
    expect(apart.contains(66), isTrue);
  });
}
