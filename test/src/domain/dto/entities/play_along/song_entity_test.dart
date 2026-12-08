import 'package:flutter_test/flutter_test.dart';

import '../../../../fixtures/song_fixture.dart';

void main() {
  test('given the fixture piano with a chord tied over the bar '
      'when its notes are counted '
      'then a tied note counts once, over both staves', () {
    expect(songFixture().noteCount('piano'), 6);
  });
}
