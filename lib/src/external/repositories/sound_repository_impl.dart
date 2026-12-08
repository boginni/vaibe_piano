import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:music_synth/music_synth.dart';

import '../../domain/dto/entities/score_instrument_entity.dart';
import '../../domain/dto/entities/sound_entity.dart';
import '../../domain/dto/entities/sound_family_enum.dart';
import '../../domain/dto/entities/piano_range.dart';
import '../../domain/dto/entities/synth_channel_entity.dart';
import '../../domain/failures/audio_engine_failure.dart';
import '../../domain/failures/sound_load_failure.dart';
import '../../domain/failures/sound_font_failure.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/soloud_engine_datasource.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../datasources/soloud_percussion_datasource.dart';
import '../datasources/sound_font_file_datasource.dart';
import '../datasources/soundfont_datasource.dart';
import '../audio/wav_encoder.dart';

class SoundRepositoryImpl implements SoundRepository {
  SoundRepositoryImpl(
    this.engine,
    this.keys,
    this.percussion,
    this.soundFont,
    this.soundFontFile,
    this.synthPiano,
  );

  static const _presetIdPrefix = 'sf2:';

  final SoloudEngineDatasource engine;
  final SoloudKeysDatasource keys;
  final SoloudPercussionDatasource percussion;
  final SoundFontDatasource soundFont;
  final SoundFontFileDatasource soundFontFile;
  // The synth piano, music_synth's SimpleKeySampler.
  final KeySampler synthPiano;

  final Map<String, SynthInstrumentEntity> _presets = {};

  // Counts each channel's selections, so a slow one can tell it was
  // overtaken.
  final Map<SynthChannelEntity, int> _selections = {};

  // Sounds loaded or loading, shared by the channels that play them. Keyed
  // by listing too: a new SoundFont reuses the ids.
  final Map<String, Future<LoadedSound>> _loads = {};
  int _listing = 0;

  // The load each channel plays, and how many selections wait on each load.
  final Map<SynthChannelEntity, String> _playing = {};
  final Map<String, int> _waiting = {};

  @override
  Future<Result<void>> start() async {
    try {
      await engine.init();
      keys.open();
      // Loaded first so the metronome runs while the sound is prepared.
      await percussion.load();
      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<List<SoundEntity>>> listSounds() async {
    final List<(int, SynthInstrumentEntity)> presets;
    try {
      final path = await soundFontFile.read();
      presets = path == null ? [] : [...(await soundFont.open(path)).indexed];
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
    presets.sort((x, y) {
      final (a, b) = (x.$2, y.$2);
      return a.percussion != b.percussion
          ? (a.percussion ? 1 : -1)
          : a.program != b.program
          ? a.program.compareTo(b.program)
          : a.bank.compareTo(b.bank);
    });
    _listing++;
    _presets
      ..clear()
      ..addEntries(
        presets.map((p) => MapEntry('$_presetIdPrefix${p.$1}', p.$2)),
      );
    return Result.success([
      for (final MapEntry(key: id, value: preset) in _presets.entries)
        SoundEntity(
          id: id,
          name: preset.name,
          family: preset.percussion
              ? SoundFamilyEnum.drumKits
              : SoundFamilyEnum.ofProgram(preset.program),
        ),
      SoundEntity.synthPiano,
    ]);
  }

  @override
  Future<Result<bool>> chooseSoundFont({required String label}) async {
    try {
      final path = await soundFontFile.pick(label: label);
      if (path == null) {
        return const Result.success(false);
      }
      await soundFont.open(path);
      await soundFontFile.write(path);
      return const Result.success(true);
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  ) async {
    final selection = _selections[channel] = (_selections[channel] ?? 0) + 1;
    final key = '$_listing:${sound.id}';
    _waiting[key] = (_waiting[key] ?? 0) + 1;
    try {
      final loaded = await (_loads[key] ??= _load(sound));
      if (selection != _selections[channel]) {
        return const Result.success();
      }
      final previous = _playing[channel];
      _playing[channel] = key;
      keys.channel(channel.id).useSound(loaded);
      if (previous != null && previous != key) {
        // Disposing a source silences it at once, so let the fades finish.
        Timer(SoloudKeysChannel.fadeTime * 2, () => _disposeIfUnused(previous));
      }
      return const Result.success();
    } catch (e, s) {
      unawaited(_loads.remove(key)?.then((_) {}, onError: (_) {}));
      return Result.failure(SoundLoadFailure(sound, e, s));
    } finally {
      _waiting[key] = _waiting[key]! - 1;
      if (_waiting[key] == 0) {
        _waiting.remove(key);
        _disposeIfUnused(key);
      }
    }
  }

  @override
  SoundEntity? soundFor(ScoreInstrumentEntity instrument) {
    final program =
        instrument.program ??
        GeneralMidiInstrumentEnum.ofName(instrument.name)?.program;
    if (program == null) {
      return null;
    }
    MapEntry<String, SynthInstrumentEntity>? best;
    for (final entry in _presets.entries) {
      final preset = entry.value;
      if (preset.percussion || preset.program != program) {
        continue;
      }
      if (best == null || preset.bank < best.value.bank) {
        best = entry;
      }
    }
    if (best == null) {
      return null;
    }
    return SoundEntity(
      id: best.key,
      name: best.value.name,
      family: SoundFamilyEnum.ofProgram(program),
    );
  }

  @override
  void dropChannel(SynthChannelEntity channel) {
    // Overtakes a selection still loading.
    _selections[channel] = (_selections[channel] ?? 0) + 1;
    final playing = _playing.remove(channel);
    keys.channel(channel.id).clearSound();
    if (playing != null) {
      Timer(SoloudKeysChannel.fadeTime * 2, () => _disposeIfUnused(playing));
    }
  }

  Future<LoadedSound> _load(SoundEntity sound) async {
    final preset = _presets[sound.id];
    final samples = preset != null
        ? await _renderPreset(preset)
        : await _renderBuiltIn(sound);
    return keys.loadSound(samples, letRing: preset?.percussion ?? false);
  }

  // Once no channel plays it nor waits for it.
  void _disposeIfUnused(String key) {
    if (_playing.containsValue(key) || _waiting.containsKey(key)) {
      return;
    }
    final load = _loads.remove(key);
    unawaited(load?.then(keys.disposeSound, onError: (_) {}));
  }

  @override
  Future<void> stop() async {
    keys.close();
    engine.dispose();
  }

  Future<Map<int, KeySample>> _renderPreset(
    SynthInstrumentEntity preset,
  ) async => _wavs(
    await soundFont.render(preset, PianoRange.lowest, PianoRange.highest),
  );

  Future<Map<int, KeySample>> _renderBuiltIn(SoundEntity sound) async {
    if (sound != SoundEntity.synthPiano) {
      throw ArgumentError.value(sound.id, 'sound', 'Unknown');
    }
    return _wavs(
      await synthPiano.keySamples(
        SimpleKeySampler.piano,
        lowest: PianoRange.lowest,
        highest: PianoRange.highest,
      ),
    );
  }

  // SoLoud loads sounds from WAV files in memory.
  static Map<int, KeySample> _wavs(List<KeySampleEntity?> keys) => {
    for (final (i, key) in keys.indexed)
      if (key != null)
        PianoRange.lowest + i: KeySample(
          encodeWav(key.samples, 1, PcmFormat.sampleRate),
          loopStart: key.loopStart,
        ),
  };
}
