import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../domain/repositories/synth_repository.dart';
import '../audio/synth_channel_player.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../stores/synth_channels_store.dart';

class SynthRepositoryImpl implements SynthRepository {
  const SynthRepositoryImpl(this.keys, {required this.store});

  final SoloudKeysDatasource keys;
  final SynthChannelsStore store;

  @override
  void perform(SynthChannelEntity channel, MidiEvent event) {
    final player = store.players[channel] ??= SynthChannelPlayer(
      keys.channel(channel.id, target: channel.output)
        ..reverbAdded = store.isReverbAdded,
    );

    player.perform(event);
  }

  @override
  void release(SynthChannelEntity channel) =>
      store.players[channel]?.releaseAll();

  @override
  void releaseAll() {
    for (final player in store.players.values) {
      player.releaseAll();
    }
  }

  @override
  void setReverbAdded(bool isAdded) {
    store.isReverbAdded = isAdded;

    for (final player in store.players.values) {
      player.keys.reverbAdded = isAdded;
    }
  }
}
