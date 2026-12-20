import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/midi_event.dart';
import '../dto/entities/sound/synth_channel_entity.dart';

abstract interface class SynthRepository {
  Future<Result<void>> perform(SynthChannelEntity channel, MidiEvent event);

  Future<Result<void>> release(SynthChannelEntity channel);

  Future<Result<void>> releaseAll();

  Future<Result<void>> setReverbAdded(bool isAdded);
}
