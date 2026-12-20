import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:metronome/metronome.dart';

import '../../domain/dto/entities/metronome/metronome_settings_entity.dart';

class MetronomeSettingsStore {
  final beats = StreamController<Result<MetronomeTick>>.broadcast();
  MetronomeSettingsEntity playing = const MetronomeSettingsEntity();
  MetronomeSettingsEntity? unsaved;
}
