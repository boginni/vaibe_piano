import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:metronome/metronome.dart';

import '../dto/entities/metronome/metronome_settings_entity.dart';

abstract interface class MetronomeRepository {
  Future<Result<MetronomeSettingsEntity>> load();

  Future<Result<void>> save(MetronomeSettingsEntity settings);

  Future<Result<void>> flush();

  void start(
    MetronomeSettingsEntity settings, {
    required void Function(int beat) onBeat,
  });

  /// Counts [settings]' beats in, false when stopped before the end.
  Future<Result<bool>> countIn(
    MetronomeSettingsEntity settings, {
    required void Function(int beat, int left) onBeat,
  });

  void update(MetronomeSettingsEntity settings);

  void stop();

  void playTick(MetronomeSettingsEntity settings, MetronomeTick tick);
}
