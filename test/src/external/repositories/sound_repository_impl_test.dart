import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:music_synth/music_synth.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/synth_channel_entity.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_engine_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_keys_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_percussion_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/sound_font_file_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/soundfont_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/sound_repository_impl.dart';

class _Keys implements SoloudKeysDatasource {
  int loads = 0;
  final List<int> disposed = [];
  final Map<String, _Channel> channels = {};

  @override
  Future<LoadedSound> loadSound(
    Map<int, KeySample> samples, {
    bool letRing = false,
  }) async {
    loads++;
    return _Loaded(loads);
  }

  @override
  Future<void> disposeSound(LoadedSound sound) async =>
      disposed.add((sound as _Loaded).number);

  @override
  _Channel channel(String name) => channels[name] ??= _Channel();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Loaded implements LoadedSound {
  _Loaded(this.number);

  final int number;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Channel implements SoloudKeysChannel {
  int? using;

  @override
  void useSound(LoadedSound sound) => using = (sound as _Loaded).number;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _SynthPiano implements KeySampler {
  int renders = 0;

  @override
  Future<List<KeySampleEntity?>> keySamples(
    SynthInstrumentEntity instrument, {
    required int lowest,
    required int highest,
  }) async {
    renders++;
    return [KeySampleEntity(Float32List(0))];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Unused
    implements
        SoloudEngineDatasource,
        SoloudPercussionDatasource,
        SoundFontDatasource,
        SoundFontFileDatasource {
  // No SoundFont chosen.
  @override
  Future<String?> read() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  const input = SynthChannelEntity.input;
  const song = SynthChannelEntity.part('P1');
  const other = SoundEntity(
    id: 'unknown',
    name: 'Unknown',
    family: SoundFamilyEnum.organ,
  );

  late _Keys keys;
  late _SynthPiano synthPiano;
  late SoundRepositoryImpl repository;

  setUp(() {
    keys = _Keys();
    synthPiano = _SynthPiano();
    final unused = _Unused();
    repository = SoundRepositoryImpl(
      unused,
      keys,
      unused,
      unused,
      unused,
      synthPiano,
    );
  });

  test('given both channels '
      'when they pick the same sound at once '
      'then it is rendered and loaded once, and both play it', () async {
    await Future.wait([
      repository.selectSound(song, SoundEntity.synthPiano),
      repository.selectSound(input, SoundEntity.synthPiano),
    ]);

    expect((synthPiano.renders, keys.loads), (1, 1));
    expect(keys.channel('part:P1').using, 1);
    expect(keys.channel('input').using, 1);
  });

  test('given both channels on one sound '
      'when one channel fails to load another, then the other channel moves '
      'then the shared sound is kept until no channel plays it', () {
    fakeAsync((async) {
      repository
        ..selectSound(song, SoundEntity.synthPiano)
        ..selectSound(input, SoundEntity.synthPiano);
      async.flushMicrotasks();

      // An unknown sound fails: the input keeps the piano.
      repository.selectSound(input, other);
      async.elapse(const Duration(seconds: 1));
      expect(keys.disposed, isEmpty);
      expect(keys.channel('input').using, 1);

      repository.selectSound(song, SoundEntity.synthPiano);
      async.elapse(const Duration(seconds: 1));
      expect(keys.disposed, isEmpty);
    });
  });

  test('given a channel playing a sound alone '
      'when it picks another '
      'then the old one is freed once its notes have faded', () {
    fakeAsync((async) {
      repository.selectSound(song, SoundEntity.synthPiano);
      async.flushMicrotasks();
      repository.listSounds();
      async.flushMicrotasks();

      // After a new listing the same id is a new load.
      repository.selectSound(song, SoundEntity.synthPiano);
      async.flushMicrotasks();
      expect(keys.channel('part:P1').using, 2);
      expect(keys.disposed, isEmpty);

      async.elapse(SoloudKeysChannel.fadeTime * 2);
      expect(keys.disposed, [1]);
    });
  });
}
