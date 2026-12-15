import 'package:flutter_test/flutter_test.dart';
import 'package:music_synth/music_synth.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/audio_output_target_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/failures/sound_font_failure.dart';
import 'package:vaibe_piano/src/domain/failures/sound_load_failure.dart';
import 'package:vaibe_piano/src/external/datasources/previewed_sound_font_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_keys_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/sound_font_preview_repository_impl.dart';
import 'package:vaibe_piano/src/external/stores/previewed_sound_font_store.dart';

class _Keys implements SoloudKeysDatasource {
  final Map<String, _Channel> channels = {};

  @override
  _Channel channel(
    String name, {
    AudioOutputTargetEnum target = AudioOutputTargetEnum.mySound,
  }) => channels[name] ??= _Channel();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Loaded implements LoadedSoundModel {
  const _Loaded(this.name);

  final String name;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Channel implements SoloudKeysChannel {
  String? using;
  int cleared = 0;

  @override
  void useSound(LoadedSoundModel sound) => using = (sound as _Loaded).name;

  @override
  void clearSound() {
    cleared++;
    using = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _Previewed implements PreviewedSoundFontDatasource {
  _Previewed(this.presets);

  final List<SynthInstrumentEntity> presets;
  Exception? broken;
  int closes = 0;
  final List<String> loaded = [];

  @override
  Future<List<SynthInstrumentEntity>> open(String path) async {
    if (broken case final broken?) {
      throw broken;
    }
    return presets;
  }

  @override
  int sizeOf(String path) => 2048;

  @override
  Future<LoadedSoundModel> load(String id, SynthInstrumentEntity preset) async {
    loaded.add(id);
    return _Loaded(preset.name);
  }

  @override
  Future<void> close() async => closes++;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

SynthInstrumentEntity _preset(int program, String name) =>
    SynthInstrumentEntity(bank: 0, program: program, name: name);

void main() {
  const font = SoundFontEntity('/downloads/font.sf2');

  late _Keys keys;
  late _Previewed previewed;
  late SoundFontPreviewRepositoryImpl repository;

  setUp(() {
    keys = _Keys();
    previewed = _Previewed([
      _preset(19, 'Church Organ'),
      _preset(0, 'Grand Piano'),
    ]);
    repository = SoundFontPreviewRepositoryImpl(
      previewed,
      keys,
      store: PreviewedSoundFontStore(),
    );
  });

  test('given a General MIDI SoundFont '
      'when it is previewed '
      'then its own sounds are listed in order, without the synth piano, '
      'with its size', () async {
    final preview = (await repository.open(font)).success;

    expect(preview.soundFont, font);
    expect(preview.sizeInBytes, 2048);
    expect(
      [for (final s in preview.sounds) (s.name, s.family)],
      [
        ('Grand Piano', SoundFamilyEnum.ofProgram(0)),
        ('Church Organ', SoundFamilyEnum.ofProgram(19)),
      ],
    );
    expect(preview.sounds, isNot(contains(SoundEntity.synthPiano)));
  });

  test('given a file that is no SoundFont '
      'when it is previewed '
      'then it fails and nothing is kept open', () async {
    previewed.broken = Exception('not RIFF');

    final result = await repository.open(font);

    expect(result.failure, isA<SoundFontFailure>());
    expect(previewed.closes, 1);
  });

  test('given a preview '
      'when one of its sounds is prepared '
      'then it plays on the preview channel', () async {
    final sounds = (await repository.open(font)).success.sounds;

    final result = await repository.prepare(sounds.last);

    expect(result.isSuccess, isTrue);
    expect(keys.channel('preview').using, 'Church Organ');
  });

  test('given a preview '
      'when a sound not of it is prepared '
      'then it fails', () async {
    await repository.open(font);

    final result = await repository.prepare(SoundEntity.synthPiano);

    expect(result.failure, isA<SoundLoadFailure>());
    expect(previewed.loaded, isEmpty);
  });

  test('given a sound heard from a preview '
      'when the preview closes '
      'then the channel is silent and the SoundFont let go of', () async {
    final sounds = (await repository.open(font)).success.sounds;
    await repository.prepare(sounds.first);

    await repository.close();

    expect(keys.channel('preview').using, isNull);
    expect(previewed.closes, 1);
  });
}
