import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../domain/failures/audio_engine_failure.dart';
import '../../domain/repositories/synth_repository.dart';
import '../audio/synth_channel_player.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../stores/synth_channels_store.dart';

class SynthRepositoryImpl implements SynthRepository {
  const SynthRepositoryImpl(this.keys, {required this.store});

  final SoloudKeysDatasource keys;
  final SynthChannelsStore store;

  @override
  Future<Result<void>> perform(
    SynthChannelEntity channel,
    MidiEvent event,
  ) async {
    try {
      final player = store.players[channel] ??= SynthChannelPlayer(
        keys.channel(channel.id, target: channel.output)
          ..reverbAdded = store.isReverbAdded,
      );

      player.perform(event);

      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<void>> release(SynthChannelEntity channel) async {
    try {
      store.players[channel]?.releaseAll();

      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<void>> releaseAll() async {
    try {
      for (final player in store.players.values) {
        player.releaseAll();
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }

  @override
  Future<Result<void>> setReverbAdded(bool isAdded) async {
    try {
      store.isReverbAdded = isAdded;

      for (final player in store.players.values) {
        player.keys.reverbAdded = isAdded;
      }

      return const Result.success();
    } catch (e, s) {
      return Result.failure(AudioEngineFailure(e, s));
    }
  }
}
