import '../dto/entities/midi_event.dart';
import '../dto/entities/synth_channel_entity.dart';

// On the hot path (event to sound): every method is synchronous.
abstract interface class SynthRepository {
  void perform(SynthChannelEntity channel, MidiEvent event);

  // The channel's held and sustained notes, pedal and pitch bend.
  void release(SynthChannelEntity channel);

  // Every channel's.
  void releaseAll();
}
