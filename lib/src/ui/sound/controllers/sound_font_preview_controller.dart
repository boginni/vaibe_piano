import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/repositories/sound_font_preview_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import 'sound_font_preview_store.dart';

class SoundFontPreviewController {
  const SoundFontPreviewController(
    this.repository,
    this.synthRepository, {
    required this.store,
    this.channel = SynthChannelEntity.preview,
    this.chord = const [60, 64, 67, 72],
    this.velocity = 0.8,
  });

  final SoundFontPreviewRepository repository;
  final SynthRepository synthRepository;
  final SoundFontPreviewStore store;
  final SynthChannelEntity channel;
  final List<int> chord;
  final double velocity;

  Future<void> open(SoundFontEntity soundFont) async {
    stopHearing();
    store.state = SoundFontPreviewStoreState.loading(soundFont);

    final openResult = await repository.open(soundFont);

    if (store.soundFont != soundFont) {
      return;
    }

    if (openResult.isFailure) {
      store.state = SoundFontPreviewStoreState.failure(
        soundFont,
        openResult.failure,
      );
      openResult.failure.throwError();
    }

    store.state = SoundFontPreviewStoreState.success(openResult.success);
  }

  bool takeDialog() {
    if (store.state is SoundFontPreviewStoreInitialState || store.shown) {
      return false;
    }

    store.shown = true;

    return true;
  }

  Future<void> startHearing(SoundEntity sound) async {
    stopHearing();
    store.hearing = sound;

    final prepareResult = await repository.prepare(sound);

    if (store.hearing != sound) {
      return;
    }

    final successState = store.state;

    if (prepareResult.isFailure) {
      store.hearing = null;

      if (successState is SoundFontPreviewStoreSuccessState) {
        store.state = successState.copyWith(failure: prepareResult.failure);
      }

      prepareResult.failure.throwError();
    }

    if (successState is SoundFontPreviewStoreSuccessState &&
        successState.failure != null) {
      store.state = successState.copyWith(failure: null);
    }

    for (final note in chord) {
      final noteOn = NoteOnEvent(note, velocity);

      unawaited(_throwIfFailed(synthRepository.perform(channel, noteOn)));
    }
  }

  void stopHearing() {
    if (store.hearing == null) {
      return;
    }

    store.hearing = null;
    unawaited(_throwIfFailed(synthRepository.release(channel)));
  }

  Future<void> close() async {
    stopHearing();

    if (store.state is! SoundFontPreviewStoreInitialState) {
      store.state = SoundFontPreviewStoreState.initial();
    }

    store.shown = false;

    final closeResult = await repository.close();

    if (closeResult.isFailure) {
      closeResult.failure.throwError();
    }
  }

  Future<void> _throwIfFailed(Future<Result<void>> soundWork) async {
    final workResult = await soundWork;

    if (workResult.isFailure) {
      workResult.failure.throwError();
    }
  }
}
