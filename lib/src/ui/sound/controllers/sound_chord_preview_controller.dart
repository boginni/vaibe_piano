import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../domain/repositories/synth_repository.dart';

class SoundChordPreviewController {
  const SoundChordPreviewController(
    this.synthRepository, {
    this.previewChord = const [60, 64, 67, 72],
    this.previewVelocity = 0.8,
  });

  final SynthRepository synthRepository;
  final List<int> previewChord;
  final double previewVelocity;

  void startPreview(SynthChannelEntity channel) {
    for (final note in previewChord) {
      final noteOn = NoteOnEvent(note, previewVelocity);

      unawaited(_throwIfFailed(synthRepository.perform(channel, noteOn)));
    }
  }

  void stopPreview(SynthChannelEntity channel) {
    for (final note in previewChord) {
      final noteOff = NoteOffEvent(note);

      unawaited(_throwIfFailed(synthRepository.perform(channel, noteOff)));
    }
  }

  Future<void> _throwIfFailed(Future<Result<void>> soundWork) async {
    final workResult = await soundWork;

    if (workResult.isFailure) {
      workResult.failure.throwError();
    }
  }
}
