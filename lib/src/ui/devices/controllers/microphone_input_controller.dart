import 'dart:math' as math;

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../../domain/repositories/microphone_input_repository.dart';
import 'microphone_input_store.dart';
import 'microphone_tuner_store.dart';

class MicrophoneInputController {
  const MicrophoneInputController(
    this.repository, {
    required this.store,
    required this.tunerStore,
  });

  final MicrophoneInputRepository repository;
  final MicrophoneInputStore store;
  final MicrophoneTunerStore tunerStore;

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

  Future<void> restore() async {
    final result = await repository.savedPitchSettings();
    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
    store.pitchSettings = result.success;
    repository.usePitchSettings(result.success);
  }

  Future<void> setPitchSettings(PitchSettingsEntity settings) async {
    store.pitchSettings = settings;
    repository.usePitchSettings(settings);
    final result = await repository.savePitchSettings(settings);
    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
  }

  void togglePitchSettings() =>
      store.pitchSettingsOpen = !store.pitchSettingsOpen;

  Future<void> select(
    MicrophoneEntity? microphone, {
    required void Function(MidiEvent event) onEvent,
    void Function(List<HeardPitchEntity> pitches)? onPitch,
    HeardPitchEntity Function(List<HeardPitchEntity> pitches)? primary,
  }) async {
    if (microphone == store.selected) {
      return;
    }
    store.selected = microphone;
    if (store.listening) {
      await stop();
      await start(onEvent: onEvent, onPitch: onPitch, primary: primary);
    }
  }

  Future<void> start({
    required void Function(MidiEvent event) onEvent,
    void Function(List<HeardPitchEntity> pitches)? onPitch,
    // Which of the pitches heard together the tuner shows; the strongest
    // without one.
    HeardPitchEntity Function(List<HeardPitchEntity> pitches)? primary,
  }) async {
    if (store.listening || store.starting) {
      return;
    }
    store
      ..failure = null
      ..starting = true;
    final started = await repository.watch(
      device: store.selected,
      onEvent: onEvent,
      onPitch: (pitches) {
        if (pitches.isEmpty) {
          tunerStore.heard = const [];
          return;
        }
        final shown = primary?.call(pitches) ?? pitches.first;
        tunerStore.heard = [
          shown,
          for (final pitch in pitches)
            if (!identical(pitch, shown)) pitch,
        ];
        onPitch?.call(pitches);
      },
      onFailure: (failure) {
        store
          ..listening = false
          ..failure = failure;
        tunerStore.heard = const [];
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
    tunerStore.heard = const [];
  }

  // The notes held on a key, shown on the tuner beside what is heard.
  void showKeys(Iterable<int> notes) => tunerStore.keys = [
    for (final note in notes)
      HeardPitchEntity(
        frequency: 440 * math.pow(2, (note - 69) / 12).toDouble(),
        note: note,
        cents: 0,
      ),
  ];
}
