import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/metronome/percussion_enum.dart';
import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../audio/percussion_synthesizer.dart';
import 'soloud_routes_datasource.dart';

class SoloudPercussionDatasource {
  SoloudPercussionDatasource(this._soloud, this._routes);

  final SoLoud _soloud;
  final SoloudRoutesDatasource _routes;
  Bus? _bus;

  final Map<PercussionEnum, AudioSource> _sources = {};

  Future<void> load() async {
    final bus = _bus = _soloud.createMixingBus(name: 'metronome')
      ..playOnEngine();
    _routes.add(bus, AudioOutputTargetEnum.metronome);
    for (final voice in PercussionEnum.values) {
      _sources[voice] = await _soloud.loadMem(
        'percussion_${voice.name}.wav',
        PercussionSynthesizer.render(voice),
      );
    }
  }

  void hit(PercussionEnum voice, double volume) {
    final source = _sources[voice];
    final bus = _bus;
    if (source == null || bus == null) {
      return;
    }
    bus.play(source, volume: volume);
  }
}
