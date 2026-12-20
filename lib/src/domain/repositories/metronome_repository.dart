import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:metronome/metronome.dart';

import '../dto/entities/metronome/metronome_settings_entity.dart';

abstract interface class MetronomeRepository {
  Future<Result<MetronomeSettingsEntity>> load();

  Future<Result<void>> save(MetronomeSettingsEntity settings);

  Future<Result<void>> flush();

  Stream<Result<MetronomeTick>> watchBeats();

  Future<Result<void>> start(MetronomeSettingsEntity settings);

  /// Counts [settings]' beats in, false when stopped before the end.
  Future<Result<bool>> countIn(MetronomeSettingsEntity settings);

  Future<Result<void>> update(MetronomeSettingsEntity settings);

  Future<Result<void>> stop();

  Future<Result<void>> playTick(
    MetronomeSettingsEntity settings,
    MetronomeTick tick,
  );
}
