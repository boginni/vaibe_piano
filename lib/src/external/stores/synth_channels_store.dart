import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../audio/synth_channel_player.dart';

class SynthChannelsStore {
  final Map<SynthChannelEntity, SynthChannelPlayer> players = {};
  bool isReverbAdded = false;
}
