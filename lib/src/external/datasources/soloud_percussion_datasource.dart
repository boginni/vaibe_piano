import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/metronome/percussion_enum.dart';
import '../audio/percussion_synthesizer.dart';

class SoloudPercussionDatasource {
  SoloudPercussionDatasource(this._soloud);

  final SoLoud _soloud;

  final Map<PercussionEnum, AudioSource> _sources = {};

  Future<void> load() async {
    for (final voice in PercussionEnum.values) {
      _sources[voice] = await _soloud.loadMem(
        'percussion_${voice.name}.wav',
        PercussionSynthesizer.render(voice),
      );
    }
  }

  void hit(PercussionEnum voice, double volume) {
    final source = _sources[voice];
    if (source == null) {
      return;
    }
    _soloud.play(source, volume: volume);
  }
}
