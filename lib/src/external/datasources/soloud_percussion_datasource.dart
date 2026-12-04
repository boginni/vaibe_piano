import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/percussion.dart';
import '../audio/percussion_synthesizer.dart';

class SoloudPercussionDatasource {
  SoloudPercussionDatasource(this._soloud);

  final SoLoud _soloud;

  final Map<Percussion, AudioSource> _sources = {};

  Future<void> load() async {
    for (final voice in Percussion.values) {
      _sources[voice] = await _soloud.loadMem(
        'percussion_${voice.name}.wav',
        PercussionSynthesizer.render(voice),
      );
    }
  }

  // Does nothing until loaded.
  void hit(Percussion voice, double volume) {
    final source = _sources[voice];
    if (source == null) {
      return;
    }
    _soloud.play(source, volume: volume);
  }
}
