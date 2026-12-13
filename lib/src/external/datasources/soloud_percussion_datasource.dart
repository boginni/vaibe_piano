import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/metronome/percussion_enum.dart';
import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../audio/percussion_synthesizer.dart';
import '../stores/soloud_percussion_store.dart';
import 'soloud_routes_datasource.dart';

class SoloudPercussionDatasource {
  const SoloudPercussionDatasource(
    this._soloud,
    this._routes,
    this._synthesizer, {
    required this.store,
  });

  final SoLoud _soloud;
  final SoloudRoutesDatasource _routes;
  final PercussionSynthesizer _synthesizer;
  final SoloudPercussionStore store;

  Future<void> load() async {
    final bus = store.bus = _soloud.createMixingBus(name: 'metronome')
      ..playOnEngine();

    _routes.add(bus, AudioOutputTargetEnum.metronome);

    for (final voice in PercussionEnum.values) {
      store.sources[voice] = await _soloud.loadMem(
        'percussion_${voice.name}.wav',
        _synthesizer.render(voice),
      );
    }
  }

  void hit(PercussionEnum voice, double volume) {
    final source = store.sources[voice];
    final bus = store.bus;

    if (source == null || bus == null) {
      return;
    }

    bus.play(source, volume: volume);
  }
}
