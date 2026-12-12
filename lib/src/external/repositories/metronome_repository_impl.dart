import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:metronome/metronome.dart';

import '../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../domain/dto/entities/metronome/percussion_enum.dart';
import '../../domain/failures/metronome_failure.dart';
import '../../domain/repositories/metronome_repository.dart';
import '../datasources/metronome_settings_datasource.dart';
import '../datasources/soloud_percussion_datasource.dart';
import '../dto/models/metronome_settings_model.dart';

class MetronomeRepositoryImpl implements MetronomeRepository {
  MetronomeRepositoryImpl(this.percussion, this.datasource, this.metronome);

  static const double _accent = 1.0;
  static const double _normal = 0.6;
  static const double _between = 0.3;
  static const _settling = Duration(milliseconds: 400);

  final SoloudPercussionDatasource percussion;
  final MetronomeSettingsDatasource datasource;
  final Metronome metronome;

  MetronomeSettingsEntity _settings = const MetronomeSettingsEntity();
  MetronomeSettingsEntity? _unsaved;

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
    _unsaved = settings;
    await Future<void>.delayed(_settling);
    return identical(_unsaved, settings) ? flush() : const Result.success();
  }

  @override
  Future<Result<void>> flush() async {
    final settings = _unsaved;
    _unsaved = null;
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
    _settings = settings;
    metronome.start(
      settings.tempo,
      onTick: (tick) {
        playTick(_settings, tick);
        if (tick.isBeat) {
          onBeat(tick.beat);
        }
      },
    );
  }

  @override
  Future<bool> countIn(
    MetronomeSettingsEntity settings, {
    required void Function(int beat, int left) onBeat,
  }) {
    // The plain beats are counted, whatever the rhythm.
    _settings = settings.copyWith(rhythm: MetronomeRhythmEnum.beats);
    return metronome.countIn(
      settings.tempo,
      beats: settings.countIn,
      onTick: (tick) {
        playTick(_settings, tick);
        onBeat(tick.beat, tick.left!);
      },
    );
  }

  @override
  void update(MetronomeSettingsEntity settings) {
    _settings = settings;
    metronome.update(settings.tempo);
  }

  @override
  void stop() => metronome.stop();

  @override
  void playTick(MetronomeSettingsEntity settings, MetronomeTick tick) {
    final sound = settings.tickSound;
    final drums = sound == MetronomeTickSoundEnum.drumKit;
    if (!settings.rhythm.sounds(tick.part)) {
      return;
    }
    final downbeat = settings.accent && tick.isDownbeat;
    final level = downbeat
        ? _accent
        : tick.isBeat
        ? _normal
        : _between;

    void hit(PercussionEnum voice, [double? at]) =>
        percussion.hit(voice, (at ?? level) * settings.volume);

    switch (sound) {
      case MetronomeTickSoundEnum.click:
        hit(downbeat ? .clickAccent : .click);
      case MetronomeTickSoundEnum.woodblock:
        hit(downbeat ? .woodblockAccent : .woodblock);
      case MetronomeTickSoundEnum.cowbell:
        hit(downbeat ? .cowbellAccent : .cowbell);
      case MetronomeTickSoundEnum.hiHat:
        hit(.hiHat);
      case MetronomeTickSoundEnum.drumKit:
        hit(.hiHat, tick.isBeat ? 0.55 : _between);
    }
    if (drums && tick.isBeat) {
      final backbeat =
          tick.beat.isOdd || (settings.beatsPerBar == 3 && tick.beat != 0);
      backbeat ? hit(.snare, 0.8) : hit(.kick, _accent);
    }
  }
}
