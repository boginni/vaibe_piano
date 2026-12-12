import 'dart:async';

import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../play_along/controllers/play_along_controller.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../sound/controllers/sound_controller.dart';

class PracticeController {
  const PracticeController({
    required this.soundController,
    required this.playAlongController,
  });

  final SoundController soundController;
  final PlayAlongController playAlongController;

  void togglePart(String part) {
    playAlongController.togglePart(part);
    unawaited(matchInput());
  }

  Future<void> setMatchInstrument(bool on) async {
    soundController.setMatching(on);
    await matchInput();
  }

  Future<void> matchInput({bool keepInput = false}) {
    final state = playAlongController.store.state;
    final yours =
        soundController.store.matching && state is PlayAlongStoreReadyState
        ? state.song.instruments
              .where((i) => state.parts.contains(i.part))
              .firstOrNull
        : null;
    return soundController.matchInput(
      yours == null ? null : SynthChannelEntity.part(yours.part),
      keepInput: keepInput,
    );
  }
}
