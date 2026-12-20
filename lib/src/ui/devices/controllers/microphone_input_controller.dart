import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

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

    if (result.success.contains(store.selected) == false) {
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

    final useResult = await repository.usePitchSettings(result.success);

    if (useResult.isFailure) {
      store.failure = useResult.failure;
      useResult.failure.throwError();
    }
  }

  Future<void> setPitchSettings(PitchSettingsEntity settings) async {
    store.pitchSettings = settings;

    final useResult = await repository.usePitchSettings(settings);

    if (useResult.isFailure) {
      store.failure = useResult.failure;
      useResult.failure.throwError();
    }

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

    HeardPitchEntity Function(List<HeardPitchEntity> pitches)? primary,
  }) async {
    if (store.listening || store.starting) {
      return;
    }

    store
      ..failure = null
      ..starting = true;

    store
      ..notes = repository.watchNotes().listen(onEvent)
      ..pitches = repository.watchPitches().listen(
        (pitchesResult) =>
            _showPitches(pitchesResult, onPitch: onPitch, primary: primary),
      );

    final startResult = await repository.startListening(
      device: store.selected,
    );

    store.starting = false;

    if (startResult.isFailure) {
      await _stopWatching();
      store.failure = startResult.failure;
      startResult.failure.throwError();
    }

    store.listening = true;
  }

  void _showPitches(
    Result<List<HeardPitchEntity>> pitchesResult, {
    required void Function(List<HeardPitchEntity> pitches)? onPitch,
    required HeardPitchEntity Function(List<HeardPitchEntity> pitches)? primary,
  }) {
    if (pitchesResult.isFailure) {
      store
        ..listening = false
        ..failure = pitchesResult.failure;
      tunerStore.heard = const [];
      unawaited(_stopWatching());
      pitchesResult.failure.throwError();
    }

    final pitches = pitchesResult.success;

    if (pitches.isEmpty) {
      tunerStore.heard = const [];

      return;
    }

    final shownPitch = primary?.call(pitches) ?? pitches.first;
    final otherPitches = pitches.where(
      (pitch) => identical(pitch, shownPitch) == false,
    );

    tunerStore.heard = [shownPitch, ...otherPitches];
    onPitch?.call(pitches);
  }

  Future<void> _stopWatching() async {
    await store.notes?.cancel();
    await store.pitches?.cancel();
    store
      ..notes = null
      ..pitches = null;
  }

  Future<void> stop() async {
    if (store.listening == false) {
      return;
    }

    store.listening = false;
    final stopResult = await repository.stopListening();

    await _stopWatching();
    tunerStore.heard = const [];

    if (stopResult.isFailure) {
      stopResult.failure.throwError();
    }
  }

  void showKeys(Iterable<int> notes) => tunerStore.keys = [
    for (final note in notes) HeardPitchEntity.ofNote(note),
  ];
}
