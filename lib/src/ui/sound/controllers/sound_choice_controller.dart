import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/sound/sound_choice_entity.dart';
import '../../../domain/repositories/sound_choice_repository.dart';
import 'sound_store.dart';

/// Keeps what the player sounds like, for the next time the app opens.
class SoundChoiceController {
  const SoundChoiceController(
    this.soundChoiceRepository, {
    required this.store,
  });

  final SoundChoiceRepository soundChoiceRepository;
  final SoundStore store;

  Future<Result<SoundChoiceEntity?>> restore() async {
    final savedSoundResult = await soundChoiceRepository.read();

    if (savedSoundResult.isSuccess) {
      if (savedSoundResult.success case final savedSound?) {
        store
          ..soundToRestore = savedSound
          ..matching = savedSound.matching;
      }
    }

    return savedSoundResult;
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
