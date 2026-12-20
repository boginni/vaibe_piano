import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/external/datasources/clipboard_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/fingerings_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/fingering_repository_impl.dart';

import '../../fixtures/song_fixture.dart';

class _FakeFingeringsDatasource implements FingeringsDatasource {
  final Map<String, Map<String, String>> saved = {};
  Map<String, dynamic>? request;
  Map<String, dynamic>? retry;

  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, String>> read(String path) async => {...?saved[path]};

  @override
  Future<void> write(String path, Map<String, String> fingers) async =>
      saved[path] = fingers;

  @override
  Future<Map<String, dynamic>?> readRequest() async => request;

  @override
  Future<void> writeRequest(Map<String, dynamic> request) async =>
      this.request = request;

  @override
  Future<Map<String, dynamic>?> readRetry() async => retry;

  @override
  Future<void> writeRetry(Map<String, dynamic>? retry) async =>
      this.retry = retry;
}

class _FakeClipboardDatasource implements ClipboardDatasource {
  String? text;

  @override
  Future<void> copy(String text) async => this.text = text;

  @override
  Future<String?> read() async => text;
}

void main() {
  late _FakeFingeringsDatasource saved;
  late _FakeClipboardDatasource clipboard;
  late FingeringRepositoryImpl repository;

  setUp(() {
    saved = _FakeFingeringsDatasource();
    clipboard = _FakeClipboardDatasource();
    repository = FingeringRepositoryImpl(saved, clipboard);
  });

  String? finger(SongEntity song, int staff, int bar, int element) =>
      song.score.staves[staff].measures[bar][element].notes.first.fingering;

  Future<void> ask({String path = '/a.mxl'}) => repository.request(
    path,
    songFixture(),
    const SheetSelectionEntity(from: 0, until: 8, parts: {'piano'}),
    isRightHand: true,
    isLeftHand: true,
    mode: FingeringRequestModeEnum.normal,
    shouldExplain: false,
  );

  test(
    'given a request copied and answered with one line wrong '
    'when the answer is pasted, the retry copied and answered '
    'then the good lines are kept at once and the retried one after',
    () async {
      await ask();
      expect(clipboard.text, startsWith('Piano fingering request.'));
      clipboard.text = '''
FINGERING
RH 1.1: 1
RH 1.2: 2
RH 1.3: 3
LH 1.1: 5
LH 2.1: 1
''';

      final first = (await repository.paste('/a.mxl', songFixture())).success;

      expect((first.notes, first.failed, first.canRetry), (4, 1, true));
      expect(finger(first.song, 0, 0, 0), '1');

      await repository.retry();
      expect(clipboard.text, contains('\nRH\n1.3: E4+G4(2)\n\nTASK'));
      expect(clipboard.text, contains('C4+E4+G4=1+3+5'));
      clipboard.text = 'FINGERING\nRH 1.3: E4+G4=2+4';

      final second = (await repository.paste('/a.mxl', songFixture())).success;
      final song = (await repository.apply('/a.mxl', songFixture())).success;

      expect((second.notes, second.failed, second.canRetry), (2, 0, false));
      expect(finger(song, 0, 0, 0), '1');
      expect(finger(song, 0, 0, 2), '2');
    },
  );

  test(
    'given a retry answered wrong again '
    'when it is pasted '
    'then it fails with no further retry',
    () async {
      await ask();
      clipboard.text = 'FINGERING\nRH 1.1: 1\nRH 1.3: 9';
      await repository.paste('/a.mxl', songFixture());
      await repository.retry();
      clipboard.text = 'FINGERING\nRH 1.2: D4=2\nRH 1.3: E4+G4=2';

      final pasted = (await repository.paste('/a.mxl', songFixture())).success;

      expect((pasted.failed, pasted.canRetry), (3, false));
    },
  );

  test(
    'given a request for another song, or none '
    'when an answer is pasted '
    'then nothing is read',
    () async {
      clipboard.text = 'FINGERING\nRH 1.1: 1';
      expect(
        (await repository.paste('/a.mxl', songFixture())).success.asked,
        isFalse,
      );
      await ask(path: '/b.mxl');

      final pasted = (await repository.paste('/a.mxl', songFixture())).success;

      expect(pasted.asked, isFalse);
      expect(saved.saved, isEmpty);
    },
  );

  test(
    'given fingering kept '
    'when it is cleared '
    'then the song has none, now and when opened again',
    () async {
      await ask();
      clipboard.text = 'FINGERING\nRH 1.1: 1';
      await repository.paste('/a.mxl', songFixture());

      final cleared = (await repository.clear('/a.mxl', songFixture())).success;

      expect(finger(cleared, 0, 0, 0), isNull);
      expect(
        finger(
          (await repository.apply('/a.mxl', songFixture())).success,
          0,
          0,
          0,
        ),
        isNull,
      );
    },
  );

  test(
    'given a request in safe mode answered with a line wrong '
    'when it is pasted '
    'then that line can still be asked again once',
    () async {
      await repository.request(
        '/a.mxl',
        songFixture(),
        const SheetSelectionEntity(from: 0, until: 4, parts: {'piano'}),
        isRightHand: true,
        isLeftHand: false,
        mode: FingeringRequestModeEnum.safe,
        shouldExplain: false,
      );
      clipboard.text =
          'FINGERING\nRH 1.1: C4=1\nRH 1.2: E4=2\nRH 1.3: E4+G4=2+4';

      final pasted = (await repository.paste('/a.mxl', songFixture())).success;

      expect((pasted.failed, pasted.canRetry), (1, true));
    },
  );
}
