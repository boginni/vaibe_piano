import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/song_path_model.dart';

void main() {
  test('given a file picked in a browser, a blob URL with no name '
      'when its path is kept '
      'then its name comes back from it, spaces and all', () {
    final picked = SongPathModel.picked(
      'blob:https://vaibe-piano-online.web.app/3f2a-91c0',
      name: 'Minuet in G.mxl',
    );

    expect(picked.path, startsWith('blob:https://vaibe-piano-online.web.app/'));
    expect(SongPathModel(picked.path).fileName, 'Minuet in G.mxl');
    expect(picked.canReopen, isFalse);
  });

  test('given a file picked on a computer or a phone '
      'when its path is kept '
      'then it is as it was, named by its last part', () {
    final picked = SongPathModel.picked(
      r'C:\scores\minuet#2.musicxml',
      name: 'minuet#2.musicxml',
    );

    expect(picked.path, r'C:\scores\minuet#2.musicxml');
    expect(picked.fileName, 'minuet#2.musicxml');
    expect(picked.canReopen, isTrue);
    expect(
      const SongPathModel('/scores/bach/prelude.mxl').fileName,
      'prelude.mxl',
    );
  });
}
