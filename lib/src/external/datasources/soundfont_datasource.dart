import 'dart:io';
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';

class SoundFontDatasource {
  SoundFontDatasource();

  String? _path;
  SoundFontKeySampler? _sampler;
  List<SynthInstrumentEntity> _instruments = const [];

  Future<List<SynthInstrumentEntity>> open(String path) async {
    if (path == _path && _sampler != null) {
      return _instruments;
    }
    final sampler = SoundFontKeySampler(
      loadSoundFont: () async =>
          ByteData.sublistView(await File(path).readAsBytes()),
    );
    final List<SynthInstrumentEntity> instruments;
    try {
      instruments = await sampler.instruments();
    } catch (_) {
      await sampler.dispose();
      rethrow;
    }
    await _sampler?.dispose();
    _sampler = sampler;
    _instruments = instruments;
    _path = path;
    return instruments;
  }

  Future<List<KeySampleEntity?>> render(
    SynthInstrumentEntity instrument,
    int lowest,
    int highest,
  ) {
    final sampler = _sampler;
    if (sampler == null) {
      throw StateError('The SoundFont is not open');
    }
    return sampler.keySamples(instrument, lowest: lowest, highest: highest);
  }
}
