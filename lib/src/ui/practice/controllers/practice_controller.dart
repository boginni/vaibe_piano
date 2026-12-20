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
    playAlongController.runController.togglePart(part);
    unawaited(matchPlayerToInstrument());
  }

  Future<void> setMatchInstrument(bool isOn) async {
    soundController.setMatching(isOn);
    await matchPlayerToInstrument();
  }

  Future<void> matchPlayerToInstrument() async {
    final instrument = _instrumentToMatch;

    instrument == null
        ? soundController.stopMatchingInstrument()
        : await soundController.matchPlayerToInstrument(instrument);
  }

  Future<void> matchInstrumentToPlayer() async {
    final instrument = _instrumentToMatch;

    instrument == null
        ? soundController.stopMatchingInstrument()
        : await soundController.matchInstrumentToPlayer(instrument);
  }

  SynthChannelEntity? get _instrumentToMatch {
    final state = playAlongController.store.state;

    if (state is PlayAlongStoreSuccessState && soundController.store.matching) {
      final firstPlayed = state.song.pitchedInstruments
          .where((instrument) => state.parts.contains(instrument.part))
          .firstOrNull;

      return firstPlayed == null
          ? null
          : SynthChannelEntity.part(firstPlayed.part);
    }

    return null;
  }
}
