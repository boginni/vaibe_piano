import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../../domain/repositories/sound_choice_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import 'sound_store.dart';

class SoundChoiceController {
  const SoundChoiceController(
    this.soundChoiceRepository,
    this.synthRepository, {
    required this.store,
  });

  final SoundChoiceRepository soundChoiceRepository;
  final SynthRepository synthRepository;
  final SoundStore store;

  Future<void> restore() async {
    final savedSoundResult = await soundChoiceRepository.read();

    if (savedSoundResult.isFailure) {
      final successState = store.successState;

      if (successState != null) {
        store.state = successState.copyWith(failure: savedSoundResult.failure);
      }

      savedSoundResult.failure.throwError();
    }

    final savedSound = savedSoundResult.success;

    if (savedSound == null) {
      return;
    }

    store
      ..soundToRestore = savedSound
      ..matching = savedSound.matching;
    _restoreControls(savedSound);
  }

  void _restoreControls(SoundChoiceEntity savedSound) {
    final successState = store.successState;

    if (successState == null) {
      return;
    }

    savedSound.controls.forEach((control, controlValue) {
      synthRepository.perform(
        successState.playerChannel,
        ControlChangeEvent(control, controlValue),
      );
    });

    store.updateChannel(
      successState.playerChannel,
      (player) => player.copyWith(
        controls: {...player.controls, ...savedSound.controls},
        preset: savedSound.preset,
      ),
    );
  }

  Future<void> save() async {
    final player = store.successState?.player;

    if (player == null) {
      return;
    }

    final soundToRestore = store.soundToRestore;
    final saveResult = await soundChoiceRepository.save(
      SoundChoiceEntity(
        soundId: soundToRestore?.soundId ?? player.sound.id,
        soundName: soundToRestore?.soundName ?? player.sound.name,
        controls: player.controls,
        preset: player.preset,
        matching: store.matching,
      ),
    );

    if (saveResult.isFailure) {
      saveResult.failure.throwError();
    }
  }

  Future<void> flush() async {
    final flushResult = await soundChoiceRepository.flush();

    if (flushResult.isFailure) {
      flushResult.failure.throwError();
    }
  }
}
