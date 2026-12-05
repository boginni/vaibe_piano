import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/instrument_entity.dart';
import '../../domain/dto/entities/instrument_family.dart';
import '../../domain/dto/entities/piano_range.dart';
import '../../domain/failures/audio_engine_failure.dart';
import '../../domain/failures/instrument_load_failure.dart';
import '../../domain/failures/sound_font_failure.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/soloud_engine_datasource.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../datasources/soloud_percussion_datasource.dart';
import '../datasources/sound_font_file_datasource.dart';
import '../datasources/soundfont_datasource.dart';
import '../datasources/synth_piano_datasource.dart';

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
  final SynthPianoDatasource synthPiano;

  final Map<String, SoundFontPreset> _presets = {};

  // Counts selections, so a slow one can tell it was overtaken.
  int _selection = 0;

  @override
  Future<Result<void>> start() async {
    try {
      await engine.init();
      keys.open();
      // Loaded first so the metronome runs while the instrument is prepared.
      await percussion.load();
      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<List<InstrumentEntity>>> listInstruments() async {
    final List<SoundFontPreset> presets;
    try {
      final path = await soundFontFile.read();
      presets = path == null ? [] : [...await soundFont.open(path)];
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
    presets.sort(
      (a, b) => a.isDrumKit != b.isDrumKit
          ? (a.isDrumKit ? 1 : -1)
          : a.patch != b.patch
          ? a.patch.compareTo(b.patch)
          : a.bank.compareTo(b.bank),
    );
    _presets
      ..clear()
      ..addEntries(
        presets.map((p) => MapEntry('$_presetIdPrefix${p.index}', p)),
      );
    return Result.success([
      for (final MapEntry(key: id, value: preset) in _presets.entries)
        InstrumentEntity(
          id: id,
          name: preset.name,
          family: preset.isDrumKit
              ? InstrumentFamily.drumKits
              : InstrumentFamily.ofProgram(preset.patch),
        ),
      InstrumentEntity.synthPiano,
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
  Future<Result<void>> selectInstrument(InstrumentEntity instrument) async {
    final selection = ++_selection;
    try {
      final preset = _presets[instrument.id];
      final samples = preset != null
          ? await _renderPreset(preset)
          : await _renderBuiltIn(instrument);
      if (selection != _selection) {
        return const Result.success();
      }
      final loaded = await keys.loadInstrument(
        samples,
        letRing: preset?.isDrumKit ?? false,
      );
      if (selection != _selection) {
        await keys.disposeInstrument(loaded);
        return const Result.success();
      }
      keys.useInstrument(loaded);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(InstrumentLoadFailure(instrument, e, s));
    }
  }

  @override
  Future<void> stop() async {
    keys.close();
    engine.dispose();
  }

  Future<Map<int, KeySample>> _renderPreset(SoundFontPreset preset) async {
    final notes = await soundFont.render(
      preset,
      PianoRange.lowest,
      PianoRange.highest,
    );
    return {
      for (var i = 0; i < notes.length; i++)
        if (notes[i] case final note?)
          PianoRange.lowest + i: KeySample(note.wav, loopStart: note.loopStart),
    };
  }

  Future<Map<int, KeySample>> _renderBuiltIn(
    InstrumentEntity instrument,
  ) async {
    if (instrument != InstrumentEntity.synthPiano) {
      throw ArgumentError.value(instrument.id, 'instrument', 'Unknown');
    }
    final wavs = await synthPiano.render(PianoRange.lowest, PianoRange.highest);
    return {
      for (var i = 0; i < wavs.length; i++)
        PianoRange.lowest + i: KeySample(wavs[i]),
    };
  }
}
