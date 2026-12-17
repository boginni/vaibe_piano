import 'dart:async';

import 'package:feature_open_with/feature_open_with.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/shell/opened_file_kind_enum.dart';
import 'package:vaibe_piano/src/external/repositories/open_with_repository_impl.dart';
import 'package:vaibe_piano/src/external/stores/open_with_watch_store.dart';

class _Receiver implements OpenWithReceiver {
  _Receiver(this.launched);

  final List<OpenedPathEntity> launched;
  final sent = StreamController<OpenedPathEntity>();

  @override
  Future<List<OpenedPathEntity>> launchPaths() async => launched;

  @override
  Stream<OpenedPathEntity> openedPaths() => sent.stream;
}

class _Registration implements OpenWithRegistration {
  int registrations = 0;

  @override
  Future<void> register() async => registrations++;

  @override
  Future<void> unregister() async {}
}

const _folder = OpenedPathEntity(
  path: '/scores',
  kind: OpenedPathKindEnum.folder,
);

OpenedPathEntity _file(String path) =>
    OpenedPathEntity(path: path, kind: OpenedPathKindEnum.file);

void main() {
  test('given a folder and two files the app was started with '
      'when the launch file is asked for '
      'then it is the first file, a song by its extension', () async {
    final repository = OpenWithRepositoryImpl(
      _Receiver([_folder, _file('/a.mid'), _file('/b.sf2')]),
      _Registration(),
      store: OpenWithWatchStore(),
      registersWithSystem: false,
    );

    final result = await repository.launchFile();

    expect(
      result.success,
      const OpenedFileEntity(path: '/a.mid', kind: OpenedFileKindEnum.song),
    );
  });

  test('given the app watching '
      'when a folder and a SoundFont are sent '
      'then only the SoundFont comes', () async {
    final receiver = _Receiver(const []);
    final repository = OpenWithRepositoryImpl(
      receiver,
      _Registration(),
      store: OpenWithWatchStore(),
      registersWithSystem: false,
    );
    final files = <OpenedFileEntity>[];

    repository.watch(onFile: files.add, onFailure: (_) {});
    receiver.sent
      ..add(_folder)
      ..add(_file('/piano.sf2'));
    await pumpEventQueue();
    repository.stopWatching();

    expect(files, const [
      OpenedFileEntity(path: '/piano.sf2', kind: OpenedFileKindEnum.soundFont),
    ]);
  });

  test('given a debug build '
      'when the app registers with the system '
      'then nothing is registered', () async {
    final registration = _Registration();

    await OpenWithRepositoryImpl(
      _Receiver(const []),
      registration,
      store: OpenWithWatchStore(),
      registersWithSystem: false,
    ).registerWithSystem();

    expect(registration.registrations, 0);
  });

  test('given a release build '
      'when the app registers with the system '
      'then it is registered', () async {
    final registration = _Registration();

    final result = await OpenWithRepositoryImpl(
      _Receiver(const []),
      registration,
      store: OpenWithWatchStore(),
      registersWithSystem: true,
    ).registerWithSystem();

    expect(result.isFailure, isFalse);
    expect(registration.registrations, 1);
  });
}
