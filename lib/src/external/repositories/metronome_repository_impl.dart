import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:metronome/metronome.dart';

import '../../domain/dto/entities/metronome/metronome_levels_entity.dart';
import '../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../domain/dto/entities/metronome/percussion_enum.dart';
import '../../domain/failures/metronome_failure.dart';
import '../../domain/repositories/metronome_repository.dart';
import '../datasources/metronome_settings_datasource.dart';
import '../datasources/soloud_percussion_datasource.dart';
import '../dto/models/metronome_settings_model.dart';
import '../stores/metronome_settings_store.dart';

class MetronomeRepositoryImpl implements MetronomeRepository {
  const MetronomeRepositoryImpl(
    this.percussion,
    this.datasource,
    this.metronome, {
    required this.store,
    this.levels = const MetronomeLevelsEntity(),
    this.settle = const Duration(milliseconds: 400),
  });

  final SoloudPercussionDatasource percussion;
  final MetronomeSettingsDatasource datasource;
  final Metronome metronome;
  final MetronomeSettingsStore store;
  final MetronomeLevelsEntity levels;
  final Duration settle;

  @override
  Future<Result<MetronomeSettingsEntity>> load() async {
    try {
      return Result.success(
        MetronomeSettingsModel.fromJson(await datasource.read()),
      );
    } catch (e, s) {
      return Result.failure(MetronomeFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(MetronomeSettingsEntity settings) async {
    store.unsaved = settings;
    await Future<void>.delayed(settle);

    return identical(store.unsaved, settings)
        ? flush()
        : const Result.success();
  }

  @override
  Future<Result<void>> flush() async {
    final settings = store.unsaved;

    store.unsaved = null;

    if (settings == null) {
      return const Result.success();
    }

    try {
      await datasource.write(MetronomeSettingsModel.toJson(settings));

      return const Result.success();
    } catch (e, s) {
      return Result.failure(MetronomeFailure(e, s));
    }
  }

  @override
  void start(
    MetronomeSettingsEntity settings, {
    required void Function(int beat) onBeat,
  }) {
    store.playing = settings;
    metronome.start(
      settings.tempo,
      onTick: (tick) {
        playTick(store.playing, tick);

        if (tick.isBeat) {
          onBeat(tick.beat);
        }
      },
    );
  }

  @override
  Future<Result<bool>> countIn(
    MetronomeSettingsEntity settings, {
    required void Function(int beat, int left) onBeat,
  }) async {
    final plainBeats = settings.copyWith(rhythm: MetronomeRhythmEnum.beats);

    store.playing = plainBeats;

    try {
      return Result.success(
        await metronome.countIn(
          settings.tempo,
          beats: settings.countIn,
          onTick: (tick) {
            playTick(store.playing, tick);

            onBeat(tick.beat, tick.left!);
          },
        ),
      );
    } catch (e, s) {
      return Result.failure(MetronomeFailure(e, s));
    }
  }

  @override
  void update(MetronomeSettingsEntity settings) {
    store.playing = settings;
    metronome.update(settings.tempo);
  }

  @override
  void stop() => metronome.stop();

  @override
  void playTick(MetronomeSettingsEntity settings, MetronomeTick tick) {
    final sound = settings.tickSound;
    final isDrumKit = sound == MetronomeTickSoundEnum.drumKit;

    if (settings.rhythm.sounds(tick.part) == false) {
      return;
    }

    final isDownbeat = settings.accent && tick.isDownbeat;
    final beatLevel = tick.isBeat ? levels.beat : levels.betweenBeats;
    final level = isDownbeat ? levels.accent : beatLevel;

    void hit(PercussionEnum voice, [double? loudness]) =>
        percussion.hit(voice, (loudness ?? level) * settings.volume);

    switch (sound) {
      case MetronomeTickSoundEnum.click:
        hit(isDownbeat ? .clickAccent : .click);
      case MetronomeTickSoundEnum.woodblock:
        hit(isDownbeat ? .woodblockAccent : .woodblock);
      case MetronomeTickSoundEnum.cowbell:
        hit(isDownbeat ? .cowbellAccent : .cowbell);
      case MetronomeTickSoundEnum.hiHat:
        hit(.hiHat);
      case MetronomeTickSoundEnum.drumKit:
        hit(.hiHat, tick.isBeat ? 0.55 : levels.betweenBeats);
    }

    if (isDrumKit && tick.isBeat) {
      final isBackbeat =
          tick.beat.isOdd || (settings.beatsPerBar == 3 && tick.beat != 0);

      isBackbeat ? hit(.snare, 0.8) : hit(.kick, levels.accent);
    }
  }
}
