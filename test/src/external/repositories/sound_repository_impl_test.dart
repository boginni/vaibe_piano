import 'package:vaibe_piano/src/external/datasources/records/key_sample_record.dart';

import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:music_synth/music_synth.dart';
import 'package:vaibe_piano/src/external/datasources/loaded_sounds_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/sound_defaults_datasource.dart';
import 'package:vaibe_piano/src/external/stores/loaded_sounds_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/score_instrument_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:vaibe_piano/src/domain/failures/audio_engine_failure.dart';
import 'package:vaibe_piano/src/domain/failures/sound_font_failure.dart';
import 'package:vaibe_piano/src/domain/failures/sound_load_failure.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_engine_datasource.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_target_enum.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_keys_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_percussion_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/sound_font_file_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/soundfont_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/sound_repository_impl.dart';
import 'package:vaibe_piano/src/external/dto/models/records/kept_sound_font_record.dart';

class _Keys implements SoloudKeysDatasource {
  int loads = 0;
  final List<int> disposed = [];
  final Map<String, _Channel> channels = {};

  @override
  Future<LoadedSoundModel> loadSound(
    Map<int, KeySampleRecord> samples, {
    bool shouldLetRing = false,
  }) async {
    loads++;
    return _Loaded(loads);
  }

  @override
  Future<void> disposeSound(LoadedSoundModel sound) async =>
      disposed.add((sound as _Loaded).number);

  @override
  _Channel channel(
    String name, {
    AudioOutputTargetEnum target = AudioOutputTargetEnum.mySound,
  }) => channels[name] ??= _Channel();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Loaded implements LoadedSoundModel {
  _Loaded(this.number);

  final int number;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Channel implements SoloudKeysChannel {
  int? using;

  @override
  void useSound(LoadedSoundModel sound) => using = (sound as _Loaded).number;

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

class _EmptyFont implements SoundFontDatasource, SoundFontFileDatasource {
  @override
  Future<KeptSoundFontRecord> keep(String path) async =>
      KeptSoundFontRecord(path: path, isNewCopy: false);

  @override
  Future<List<SynthInstrumentEntity>> open(String path) async => const [];

  @override
  Future<void> write(String path, {required String sourcePath}) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Engine implements SoloudEngineDatasource {
  Exception? broken;

  @override
  Future<void> init() async {
    if (broken case final broken?) {
      throw broken;
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Percussion implements SoloudPercussionDatasource {
  @override
  Future<void> load() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Font implements SoundFontDatasource, SoundFontFileDatasource {
  _Font(this.presets);

  final List<SynthInstrumentEntity> presets;

  @override
  Future<String?> read() async => 'font.sf2';

  Exception? broken;
  final List<String> opened = [];
  final List<String> discarded = [];
  final List<(String, String)> written = [];

  @override
  Future<List<SynthInstrumentEntity>> open(String path) async {
    opened.add(path);
    if (broken case final broken?) {
      throw broken;
    }
    return presets;
  }

  @override
  Future<KeptSoundFontRecord> keep(String path) async => KeptSoundFontRecord(
    path: '/app/soundfonts/${path.split('/').last}',
    isNewCopy: true,
  );

  @override
  Future<void> discard(String path) async => discarded.add(path);

  int forgotten = 0;
  int closed = 0;

  @override
  Future<void> forget() async => forgotten++;

  @override
  Future<void> close() async => closed++;

  @override
  Future<void> write(String path, {required String sourcePath}) async =>
      written.add((path, sourcePath));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

SoundRepositoryImpl _withFont(
  List<SynthInstrumentEntity> presets, {
  _Font? file,
}) {
  final font = file ?? _Font(presets);
  return _repository(
    engine: _Engine(),
    keys: _Keys(),
    soundFont: font,
    soundFontFile: font,
    synthPiano: _SynthPiano(),
  );
}

SoundRepositoryImpl _repository({
  required SoloudEngineDatasource engine,
  required SoloudKeysDatasource keys,
  required SoundFontDatasource soundFont,
  required SoundFontFileDatasource soundFontFile,
  required KeySampler synthPiano,
}) {
  final store = LoadedSoundsStore();
  return SoundRepositoryImpl(
    engine,
    keys,
    _Percussion(),
    soundFont,
    soundFontFile,
    const SoundDefaultsDatasource(),
    LoadedSoundsDatasource(keys, soundFont, synthPiano, store: store),
    store: store,
  );
}

SynthInstrumentEntity _preset(int bank, int program, String name) =>
    SynthInstrumentEntity(
      program: program,
      name: name,
      bank: bank,
      percussion: false,
    );

void main() {
  const font = SoundFontEntity('/fonts/font.sf2');
  const input = SynthChannelEntity.input;
  const song = SynthChannelEntity.part('P1');
  const other = SoundEntity(
    id: 'unknown',
    name: 'Unknown',
    family: SoundFamilyEnum.organ,
  );

  late _Engine engine;
  late _Keys keys;
  late _SynthPiano synthPiano;
  late SoundRepositoryImpl repository;

  setUp(() {
    keys = _Keys();
    synthPiano = _SynthPiano();
    final noFont = _EmptyFont();
    repository = _repository(
      engine: engine = _Engine(),
      keys: keys,
      soundFont: noFont,
      soundFontFile: noFont,
      synthPiano: synthPiano,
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

      repository.selectSound(input, other);
      async.elapse(const Duration(seconds: 1));
      expect(keys.disposed, isEmpty);
      expect(keys.channel('input').using, 1);

      repository.selectSound(song, SoundEntity.synthPiano);
      async.elapse(const Duration(seconds: 1));
      expect(keys.disposed, isEmpty);
    });
  });

  test('given a sound kept loaded '
      'when it is picked, left, then no longer kept '
      'then it is loaded once, and freed only at the end', () {
    fakeAsync((async) {
      repository.preloadSounds({SoundEntity.synthPiano});
      async.flushMicrotasks();
      expect(keys.loads, 1);
      expect(keys.channels, isEmpty);

      repository.selectSound(input, SoundEntity.synthPiano);
      async.flushMicrotasks();
      expect(keys.channel('input').using, 1);
      repository.dropChannel(input);
      async.elapse(const Duration(seconds: 1));
      expect((keys.loads, keys.disposed.length), (1, 0));

      repository.preloadSounds({});
      async.flushMicrotasks();
      expect(keys.disposed, [1]);
    });
  });

  test('given sounds to keep loaded '
      'when one of them fails '
      'then the others are loaded, and the failure is told', () async {
    final result = await repository.preloadSounds({
      other,
      SoundEntity.synthPiano,
    });

    expect(result.failure, isA<SoundLoadFailure>());
    expect(keys.loads, 1);
  });

  test('given the app starts '
      'when the audio starts '
      'then the sound of the player is ready on their channel', () async {
    final defaultSettings = (await repository.startAudio()).success;

    expect(defaultSettings.sounds, contains(defaultSettings.playerSound));
    expect(keys.channel(defaultSettings.playerChannel.id).using, isNotNull);
    expect(keys.loads, 1);
  });

  test('given an audio engine that cannot start '
      'when the audio starts '
      'then it fails, and no sound is loaded', () async {
    engine.broken = Exception('no device');

    final result = await repository.startAudio();

    expect(result.failure, isA<AudioEngineFailure>());
    expect(keys.loads, 0);
  });

  test('given a channel playing a sound alone '
      'when it picks another '
      'then the old one is freed once its notes have faded', () {
    fakeAsync((async) {
      repository.selectSound(song, SoundEntity.synthPiano);
      async.flushMicrotasks();
      repository.openSoundFont(font);
      async.flushMicrotasks();

      repository.selectSound(song, SoundEntity.synthPiano);
      async.flushMicrotasks();
      expect(keys.channel('part:P1').using, 2);
      expect(keys.disposed, isEmpty);

      async.elapse(SoloudKeysChannel.fadeTime * 2);
      expect(keys.disposed, [1]);
    });
  });

  test(
    'given a General MIDI SoundFont '
    'when its sounds are listed '
    'then they are grouped by family and a song part finds its organ',
    () async {
      final repository = _withFont([
        _preset(0, 19, 'Church Organ'),
        _preset(0, 0, 'Yamaha Grand Piano'),
        _preset(0, 40, 'Violin'),
      ]);

      final sounds = (await repository.openSoundFont(font)).success.sounds;

      expect(
        [for (final s in sounds) (s.name, s.family, s.bank)],
        [
          ('Yamaha Grand Piano', SoundFamilyEnum.piano, null),
          ('Church Organ', SoundFamilyEnum.organ, null),
          ('Violin', SoundFamilyEnum.strings, null),
          ('Synth piano', SoundFamilyEnum.builtIn, null),
        ],
      );
      expect(
        repository
            .chooseSoundForInstrument(
              const ScoreInstrumentEntity(
                part: 'P1',
                name: 'Organ',
                program: 19,
              ),
              playerSound: SoundEntity.synthPiano,
            )
            .name,
        'Church Organ',
      );
    },
  );

  test(
    'given a SoundFont with a drum kit '
    'when a drum part chooses its sound '
    'then it gets the kit, and the synth piano with no kit',
    () async {
      final repository = _withFont([
        _preset(0, 0, 'Yamaha Grand Piano'),
        const SynthInstrumentEntity(
          program: 0,
          name: 'Standard',
          bank: 128,
          percussion: true,
        ),
      ]);
      const drums = ScoreInstrumentEntity(
        part: 'P6',
        name: 'Drums',
        percussion: true,
      );

      await repository.openSoundFont(font);

      final kit = repository.chooseSoundForInstrument(
        drums,
        playerSound: SoundEntity.synthPiano,
      );

      expect((kit.name, kit.family), ('Standard', SoundFamilyEnum.drumKits));
      expect(
        _withFont([
          _preset(0, 0, 'Yamaha Grand Piano'),
        ]).chooseSoundForInstrument(drums, playerSound: SoundEntity.synthPiano),
        SoundEntity.synthPiano,
      );
    },
  );

  test('given a SoundFont whose numbers are not General MIDI, as an organ font '
      'when its sounds are listed '
      'then they are grouped by bank in its order and a song part gets the '
      'sound of the player', () async {
    final repository = _withFont([
      _preset(1, 0, 'Viola 8'),
      _preset(0, 1, 'Prestant 4'),
      _preset(0, 0, 'Montre 8'),
      _preset(0, 2, 'Doublette 2'),
    ]);

    final sounds = (await repository.openSoundFont(font)).success.sounds;

    expect(
      [for (final s in sounds) (s.name, s.family, s.bank)],
      [
        ('Montre 8', SoundFamilyEnum.bank, 0),
        ('Prestant 4', SoundFamilyEnum.bank, 0),
        ('Doublette 2', SoundFamilyEnum.bank, 0),
        ('Viola 8', SoundFamilyEnum.bank, 1),
        ('Synth piano', SoundFamilyEnum.builtIn, null),
      ],
    );
    expect(
      repository.chooseSoundForInstrument(
        const ScoreInstrumentEntity(part: 'P1', name: 'Piano', program: 0),
        playerSound: SoundEntity.synthPiano,
      ),
      SoundEntity.synthPiano,
    );
  });

  test(
    'given a SoundFont chosen '
    'when it is used '
    'then the copy the app keeps is read and remembered, not the original',
    () async {
      final file = _Font(const []);
      final repository = _withFont(const [], file: file);

      final used = await repository.openSoundFont(
        const SoundFontEntity('/downloads/Grand.sf2'),
      );

      expect(used.success.sounds, [SoundEntity.synthPiano]);
      expect(
        used.success.soundFont,
        const SoundFontEntity('/app/soundfonts/Grand.sf2'),
      );
      expect(file.opened, ['/app/soundfonts/Grand.sf2']);
      expect(file.written, [
        ('/app/soundfonts/Grand.sf2', '/downloads/Grand.sf2'),
      ]);
    },
  );

  test('given a file that is no SoundFont '
      'when it is used '
      'then it fails, and its copy is not left behind', () async {
    final file = _Font(const [])..broken = const FormatException('not one');
    final repository = _withFont(const [], file: file);

    final used = await repository.openSoundFont(
      const SoundFontEntity('/downloads/song.sf2'),
    );

    expect(used.failure, isA<SoundFontFailure>());
    expect(file.discarded, ['/app/soundfonts/song.sf2']);
    expect(file.written, isEmpty);
  });

  test('given a SoundFont chosen before '
      'when the one in use is asked for '
      'then it is the one kept', () async {
    final repository = _withFont(const []);

    expect(
      (await repository.soundFontInUse()).success,
      const SoundFontEntity('font.sf2'),
    );
  });

  test('given a SoundFont open '
      'when it is let go of '
      'then it is closed, not opened at the next start, and only the '
      'built-in sounds are left', () async {
    final file = _Font([_preset(0, 19, 'Church Organ')]);
    final repository = _withFont(const [], file: file);
    await repository.openSoundFont(font);

    final defaults = (await repository.closeSoundFont()).success;

    expect(file.closed, 1);
    expect(file.forgotten, 1);
    expect(defaults.sounds, [SoundEntity.synthPiano]);
    expect(defaults.playerSound, SoundEntity.synthPiano);
    expect(
      repository.chooseSoundForInstrument(
        const ScoreInstrumentEntity(part: 'P1', name: 'Organ', program: 19),
        playerSound: SoundEntity.synthPiano,
      ),
      SoundEntity.synthPiano,
    );
  });
}
