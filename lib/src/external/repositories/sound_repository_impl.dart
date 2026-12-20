import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../domain/dto/entities/sound/opened_sound_font_entity.dart';
import '../../domain/dto/entities/sound/sound_entity.dart';
import '../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../domain/dto/entities/sound/default_sound_settings_entity.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../domain/failures/audio_engine_failure.dart';
import '../../domain/failures/sound_load_failure.dart';
import '../../domain/failures/sound_font_copy_failure.dart';
import '../../domain/failures/sound_font_failure.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/loaded_sounds_datasource.dart';
import '../datasources/soloud_engine_datasource.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../datasources/soloud_percussion_datasource.dart';
import '../datasources/sound_defaults_datasource.dart';
import '../datasources/sound_font_file_datasource.dart';
import '../datasources/soundfont_datasource.dart';
import '../dto/models/sound_font_sounds_model.dart';
import '../stores/loaded_sounds_store.dart';
import '../dto/models/records/kept_sound_font_record.dart';

class SoundRepositoryImpl implements SoundRepository {
  const SoundRepositoryImpl(
    this.engine,
    this.keys,
    this.percussion,
    this.soundFont,
    this.soundFontFile,
    this.soundDefaults,
    this.loadedSounds, {
    required this.store,
  });

  final SoloudEngineDatasource engine;
  final SoloudKeysDatasource keys;
  final SoloudPercussionDatasource percussion;
  final SoundFontDatasource soundFont;
  final SoundFontFileDatasource soundFontFile;
  final SoundDefaultsDatasource soundDefaults;
  final LoadedSoundsDatasource loadedSounds;
  final LoadedSoundsStore store;

  @override
  Future<Result<DefaultSoundSettingsEntity>> startAudio() async {
    try {
      await engine.init();
      keys.open();
      await percussion.load();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }

    final defaultSettings = await soundDefaults.getDefaultSoundSettings();

    final selectResult = await selectSound(
      defaultSettings.playerChannel,
      defaultSettings.playerSound,
    );

    if (selectResult.isFailure) {
      return Result.failure(selectResult.failure);
    }

    return Result.success(defaultSettings);
  }

  @override
  Future<Result<List<SoundFontEntity>>> listSoundFontsByLastUsed() async {
    try {
      final paths = await soundFontFile.readRecent();

      return Result.success([for (final path in paths) SoundFontEntity(path)]);
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<SoundFontEntity?>> soundFontInUse() async {
    try {
      final path = await soundFontFile.read();

      return Result.success(path == null ? null : SoundFontEntity(path));
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<DefaultSoundSettingsEntity>> closeSoundFont() async {
    try {
      await soundFontFile.forget();
      await soundFont.close();
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }

    store
      ..soundFontSounds = const SoundFontSoundsModel.none()
      ..soundFontsOpened += 1;

    return Result.success(await soundDefaults.getDefaultSoundSettings());
  }

  @override
  Future<Result<SoundFontEntity?>> pickSoundFontFile({
    required String label,
  }) async {
    try {
      final path = await soundFontFile.pick(label: label);

      return Result.success(path == null ? null : SoundFontEntity(path));
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<OpenedSoundFontEntity>> openSoundFont(
    SoundFontEntity soundFont,
  ) async {
    final KeptSoundFontRecord copy;

    try {
      copy = await soundFontFile.keep(soundFont.path);
    } catch (e, s) {
      return Result.failure(SoundFontCopyFailure(e, s));
    }

    try {
      final instruments = await this.soundFont.open(copy.path);

      await soundFontFile.write(copy.path, sourcePath: soundFont.path);

      final soundFontSounds = SoundFontSoundsModel.fromInstruments(instruments);

      store
        ..soundFontSounds = soundFontSounds
        ..soundFontsOpened += 1;
      final sounds = soundFontSounds.sounds;

      return Result.success(
        OpenedSoundFontEntity(
          soundFont: SoundFontEntity(copy.path),
          sounds: sounds,
          defaultSound: sounds.first,
        ),
      );
    } catch (e, s) {
      if (copy.isNewCopy) {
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
    final selection = (store.selectionCount[channel] ?? 0) + 1;

    store.selectionCount[channel] = selection;

    final loadKey = store.loadKeyOf(sound);

    store.waitingCount[loadKey] = (store.waitingCount[loadKey] ?? 0) + 1;

    try {
      final loadedSound = await loadedSounds.load(sound);

      if (selection != store.selectionCount[channel]) {
        return const Result.success();
      }

      final previousKey = store.playingByChannel[channel];

      store.playingByChannel[channel] = loadKey;
      keys.channel(channel.id, target: channel.output).useSound(loadedSound);

      if (previousKey != null && previousKey != loadKey) {
        loadedSounds.freeAfterFadeIfUnused(previousKey);
      }

      return const Result.success();
    } catch (e, s) {
      loadedSounds.forgetFailedLoad(loadKey);

      return Result.failure(SoundLoadFailure(sound, e, s));
    } finally {
      final stillWaiting = store.waitingCount[loadKey]! - 1;

      if (stillWaiting > 0) {
        store.waitingCount[loadKey] = stillWaiting;
      } else {
        store.waitingCount.remove(loadKey);
        loadedSounds.freeIfUnused(loadKey);
      }
    }
  }

  @override
  Future<Result<void>> preloadSounds(Set<SoundEntity> sounds) async {
    final wantedSounds = {
      for (final sound in sounds) store.loadKeyOf(sound): sound,
    };

    final droppedKeys = store.preloaded.difference(wantedSounds.keys.toSet());

    store.preloaded = wantedSounds.keys.toSet();
    droppedKeys.forEach(loadedSounds.freeIfUnused);
    Failure? failure;

    for (final wantedSound in wantedSounds.entries) {
      final loadKey = wantedSound.key;
      final sound = wantedSound.value;

      final isStillWanted =
          store.preloaded.contains(loadKey) &&
          loadKey == store.loadKeyOf(sound);

      if (isStillWanted == false) {
        continue;
      }

      try {
        await loadedSounds.load(sound);
      } catch (e, s) {
        loadedSounds.forgetFailedLoad(loadKey);
        failure ??= SoundLoadFailure(sound, e, s);
      }
    }

    return failure == null ? const Result.success() : Result.failure(failure);
  }

  @override
  Future<Result<Map<String, SoundEntity>>> chooseSoundsByPart(
    Iterable<ScoreInstrumentEntity> instruments, {
    required SoundEntity playerSound,
  }) async {
    try {
      final sounds = store.soundFontSounds;

      return Result.success({
        for (final instrument in instruments)
          instrument.part: sounds.findSoundOf(instrument) ?? playerSound,
      });
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<void>> dropChannel(SynthChannelEntity channel) async {
    try {
      store.selectionCount[channel] = (store.selectionCount[channel] ?? 0) + 1;
      final playingKey = store.playingByChannel.remove(channel);

      keys.channel(channel.id, target: channel.output).clearSound();

      if (playingKey != null) {
        loadedSounds.freeAfterFadeIfUnused(playingKey);
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<void>> stop() async {
    try {
      keys.close();
      engine.dispose();

      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }
}
