import '../dto/entities/midi_event.dart';
import '../dto/entities/sound/synth_channel_entity.dart';

abstract interface class SynthRepository {
  void perform(SynthChannelEntity channel, MidiEvent event);

  void release(SynthChannelEntity channel);

  void releaseAll();

  void setReverbAdded(bool isAdded);
}
