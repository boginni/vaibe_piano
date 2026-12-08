import '../../../domain/dto/entities/microphone_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/repositories/microphone_input_repository.dart';
import 'microphone_input_store.dart';
import 'microphone_tuner_store.dart';

// The microphone as an input: the notes it hears come to onEvent as a
// key's would, and its pitch to the tuner.
class MicrophoneInputController {
  const MicrophoneInputController(
    this.repository, {
    required this.store,
    required this.tunerStore,
  });

  final MicrophoneInputRepository repository;
  final MicrophoneInputStore store;
  final MicrophoneTunerStore tunerStore;

  // On demand, as the outputs are.
  Future<void> refresh() async {
    final result = await repository.listMicrophones();
    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
    store.microphones = result.success;
    if (!result.success.contains(store.selected)) {
      store.selected = null;
    }
  }

  // Listening goes on from the one picked.
  Future<void> select(
    MicrophoneEntity? microphone, {
    required void Function(MidiEvent event) onEvent,
  }) async {
    if (microphone == store.selected) {
      return;
    }
    store.selected = microphone;
    if (store.listening) {
      await stop();
      await start(onEvent: onEvent);
    }
  }

  Future<void> start({required void Function(MidiEvent event) onEvent}) async {
    if (store.listening || store.starting) {
      return;
    }
    store
      ..failure = null
      ..starting = true;
    final started = await repository.watch(
      device: store.selected,
      onEvent: onEvent,
      onPitch: (pitch) => tunerStore.pitch = pitch,
      onFailure: (failure) {
        store
          ..listening = false
          ..failure = failure;
        tunerStore.pitch = null;
        failure.throwError();
      },
    );
    store.starting = false;
    if (started.isFailure) {
      store.failure = started.failure;
      started.failure.throwError();
    }
    store.listening = true;
  }

  Future<void> stop() async {
    if (!store.listening) {
      return;
    }
    store.listening = false;
    await repository.stopWatching();
    tunerStore.pitch = null;
  }
}
