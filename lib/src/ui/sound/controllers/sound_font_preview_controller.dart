import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/repositories/sound_font_preview_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import 'sound_font_preview_store.dart';

/// A SoundFont shown before it is added, each sound heard while held.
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

  /// In place of the one shown, if any.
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

  /// Whether the page should put the dialog up: once for as long as a
  /// preview is open.
  bool takeDialog() {
    if (store.state is SoundFontPreviewStoreInitialState || store.shown) {
      return false;
    }

    store.shown = true;

    return true;
  }

  /// Heard once ready, if it is still held.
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
      synthRepository.perform(channel, NoteOnEvent(note, velocity));
    }
  }

  void stopHearing() {
    if (store.hearing == null) {
      return;
    }

    store.hearing = null;
    synthRepository.release(channel);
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
}
