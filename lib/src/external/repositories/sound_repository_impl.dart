import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:music_synth/music_synth.dart';

import '../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../domain/dto/entities/sound/sound_entity.dart';
import '../../domain/dto/entities/sound/sound_family_enum.dart';
import '../../domain/dto/entities/instrument_view/piano_range.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../domain/failures/audio_engine_failure.dart';
import '../../domain/failures/sound_load_failure.dart';
import '../../domain/failures/sound_font_copy_failure.dart';
import '../../domain/failures/sound_font_failure.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/soloud_engine_datasource.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../datasources/soloud_percussion_datasource.dart';
import '../datasources/sound_font_file_datasource.dart';
import '../datasources/soundfont_datasource.dart';
import '../dto/models/sound_font_presets_model.dart';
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
  final KeySampler synthPiano;

  final Map<String, SynthInstrumentEntity> _presets = {};
  bool _generalMidi = true;

  final Map<SynthChannelEntity, int> _selections = {};

  final Map<String, Future<LoadedSound>> _loads = {};
  int _listing = 0;

  final Map<SynthChannelEntity, String> _playing = {};
  final Map<String, int> _waiting = {};
  Set<String> _kept = const {};

  @override
  Future<Result<void>> start() async {
    try {
      await engine.init();
      keys.open();
      await percussion.load();
      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<List<SoundEntity>>> listSounds({bool soundFont = true}) async {
    final List<(int, SynthInstrumentEntity)> presets;
    try {
      final path = soundFont ? await soundFontFile.read() : null;
      presets = path == null
          ? []
          : [...(await this.soundFont.open(path)).indexed];
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
    final generalMidi = SoundFontPresetsModel.isGeneralMidi(
      presets.map((p) => p.$2),
    );
    presets.sort((x, y) {
      final (a, b) = (x.$2, y.$2);
      return a.percussion != b.percussion
          ? (a.percussion ? 1 : -1)
          : !generalMidi && a.bank != b.bank
          ? a.bank.compareTo(b.bank)
          : a.program != b.program
          ? a.program.compareTo(b.program)
          : a.bank.compareTo(b.bank);
    });
    _generalMidi = generalMidi;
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
              : generalMidi
              ? SoundFamilyEnum.ofProgram(preset.program)
              : SoundFamilyEnum.bank,
          bank: generalMidi || preset.percussion ? null : preset.bank,
        ),
      SoundEntity.synthPiano,
    ]);
  }

  @override
  Future<Result<bool>> chooseSoundFont({required String label}) async {
    try {
      final path = await soundFontFile.pick(label: label);
      return path == null ? const Result.success(false) : await _take(path);
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<List<String>>> recentSoundFonts() async {
    try {
      return Result.success(await soundFontFile.readRecent());
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<bool>> useSoundFont(String path) => _take(path);

  // Read from a copy of the app's own, so that it stays when the file it was
  // chosen from goes.
  Future<Result<bool>> _take(String path) async {
    final ({String path, bool made}) copy;
    try {
      copy = await soundFontFile.keep(path);
    } catch (e, s) {
      return Result.failure(SoundFontCopyFailure(e, s));
    }
    try {
      await soundFont.open(copy.path);
      await soundFontFile.write(copy.path, from: path);
      return const Result.success(true);
    } catch (e, s) {
      if (copy.made) {
        await soundFontFile.discard(copy.path);
      }
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<void>> selectSound(
    SynthChannelEntity channel,
    SoundEntity sound,
  ) async {
    final selection = _selections[channel] = (_selections[channel] ?? 0) + 1;
    final key = _keyOf(sound);
    _waiting[key] = (_waiting[key] ?? 0) + 1;
    try {
      final loaded = await (_loads[key] ??= _load(sound));
      if (selection != _selections[channel]) {
        return const Result.success();
      }
      final previous = _playing[channel];
      _playing[channel] = key;
      keys.channel(channel.id, target: channel.output).useSound(loaded);
      if (previous != null && previous != key) {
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

  String _keyOf(SoundEntity sound) => '$_listing:${sound.id}';

  @override
  Future<Result<void>> keepLoaded(Set<SoundEntity> sounds) async {
    final wanted = {for (final sound in sounds) _keyOf(sound): sound};
    final dropped = _kept.difference(wanted.keys.toSet());
    _kept = wanted.keys.toSet();
    dropped.forEach(_disposeIfUnused);
    Failure? failure;
    // One at a time: a sound picked meanwhile waits for one at most.
    for (final MapEntry(:key, value: sound) in wanted.entries) {
      if (!_kept.contains(key) || key != _keyOf(sound)) {
        continue;
      }
      try {
        await (_loads[key] ??= _load(sound));
      } catch (e, s) {
        unawaited(_loads.remove(key)?.then((_) {}, onError: (_) {}));
        failure ??= SoundLoadFailure(sound, e, s);
      }
    }
    return failure == null ? const Result.success() : Result.failure(failure);
  }

  @override
  SoundEntity? soundFor(ScoreInstrumentEntity instrument) {
    final program =
        instrument.program ??
        GeneralMidiInstrumentEnum.ofName(instrument.name)?.program;
    if (program == null || !_generalMidi) {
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
    _selections[channel] = (_selections[channel] ?? 0) + 1;
    final playing = _playing.remove(channel);
    keys.channel(channel.id, target: channel.output).clearSound();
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

  void _disposeIfUnused(String key) {
    if (_playing.containsValue(key) ||
        _waiting.containsKey(key) ||
        _kept.contains(key)) {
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

  static Map<int, KeySample> _wavs(List<KeySampleEntity?> keys) => {
    for (final (i, key) in keys.indexed)
      if (key != null)
        PianoRange.lowest + i: KeySample(
          encodeWav(key.samples, 1, PcmFormat.sampleRate),
          loopStart: key.loopStart,
          release: switch (key.release) {
            // The SoundFont's release is an exponential fall of 80 dB, a 20 dB
            // fall after a quarter of it; SoLoud's fade is linear, 20 dB down
            // at 90% of it, so the fade lasts 0.28 of the release.
            final seconds? => Duration(
              microseconds: (seconds * 0.28 * 1e6).round(),
            ),
            null => null,
          },
        ),
  };
}
