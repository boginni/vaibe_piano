import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:platform_io/platform_io.dart';
import 'package:vaibe_piano/src/external/datasources/local_files_datasource.dart';

class _Host implements HostPlatformDatasource {
  const _Host(this.platform);

  @override
  final HostPlatformEnum platform;

  @override
  Map<String, String> get environment => const {};

  @override
  String get pathSeparator => '/';

  @override
  String? get homeFolder => null;

  @override
  String? get temporaryFolder => null;
}

void main() {
  late Directory share;

  setUp(() => share = Directory.systemTemp.createTempSync('vaibe_files'));
  tearDown(() => share.deleteSync(recursive: true));

  // As path_provider_linux picks it.
  Future<String> support() async {
    final own = Directory('${share.path}/dev.bfranca.vaibe_piano');
    return own.existsSync() ? own.path : '${share.path}/vaibe_piano';
  }

  LocalFilesDatasource datasource({bool linux = true}) => LocalFilesDatasource(
    support,
    FileSystemDatasource.forThisPlatform(),
    _Host(linux ? HostPlatformEnum.linux : HostPlatformEnum.macos),
  );

  File file(String path, String text) => File('${share.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  test(
    'given what was saved in the folder the program is installed in '
    'when the files are prepared, twice '
    'then it is in a folder of its own, the one before left as it was',
    () async {
      file('vaibe_piano/vaibe_piano', 'the program');
      final before = file('vaibe_piano/shared_preferences.json', '{"a":1}');

      await datasource().prepare();

      final kept = File(
        '${await support()}/shared_preferences.json',
      );
      expect(kept.path, contains('dev.bfranca.vaibe_piano'));
      expect(kept.readAsStringSync(), '{"a":1}');
      expect(before.existsSync(), isTrue);

      kept.writeAsStringSync('{"a":2}');
      await datasource().prepare();
      expect(kept.readAsStringSync(), '{"a":2}');
    },
  );

  test('given the program just installed, with nothing saved '
      'when the files are prepared '
      'then they are kept apart from it all the same', () async {
    file('vaibe_piano/vaibe_piano', 'the program');

    await datasource().prepare();

    expect(await support(), endsWith('dev.bfranca.vaibe_piano'));
  });

  test('given another system than Linux '
      'when the files are prepared '
      'then nothing moves', () async {
    file('vaibe_piano/shared_preferences.json', '{}');

    await datasource(linux: false).prepare();

    expect(await support(), endsWith('/vaibe_piano'));
  });

  test(
    'given a SoundFont somewhere else '
    'when it is kept, then kept again '
    'then there is one copy of it, which stays when the original goes',
    () async {
      final original = file('downloads/Grand.sf2', 'sound');
      final files = datasource();

      final first = await files.keepSoundFont(original.path);
      final again = await files.keepSoundFont(original.path);
      final itself = await files.keepSoundFont(first.path);
      original.deleteSync();

      expect(first.path, '${await files.soundFonts()}/Grand.sf2');
      expect(
        (first.isNewCopy, again.isNewCopy, itself.isNewCopy),
        (true, false, false),
      );
      expect({first.path, again.path, itself.path}, hasLength(1));
      expect(File(first.path).readAsStringSync(), 'sound');
      expect(Directory(await files.soundFonts()).listSync(), hasLength(1));
    },
  );

  test('given two SoundFonts of the same name '
      'when both are kept '
      'then neither takes the place of the other', () async {
    final files = datasource();
    final one = await files.keepSoundFont(
      file('a/Grand.sf2', 'one').path,
    );
    final two = await files.keepSoundFont(
      file('b/Grand.sf2', 'another').path,
    );

    expect(File(one.path).readAsStringSync(), 'one');
    expect(File(two.path).readAsStringSync(), 'another');
    expect(two.path, endsWith('Grand (2).sf2'));
  });

  test('given a SoundFont that is gone '
      'when it is kept '
      'then it fails and leaves nothing half copied', () async {
    final files = datasource();

    await expectLater(
      files.keepSoundFont('${share.path}/gone.sf2'),
      throwsA(isA<LocalFileException>()),
    );

    final folder = Directory(await files.soundFonts());
    expect(folder.existsSync() ? folder.listSync() : const [], isEmpty);
  });
}
