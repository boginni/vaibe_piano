import 'dart:isolate';
import 'dart:typed_data';

import '../audio/piano_tone_synthesizer.dart';

class SynthPianoDatasource {
  const SynthPianoDatasource();

  // A few seconds of number crunching: keep it off the UI isolate.
  Future<List<Uint8List>> render(int lowest, int highest) =>
      Isolate.run(() => PianoToneSynthesizer.renderRange(lowest, highest));
}
