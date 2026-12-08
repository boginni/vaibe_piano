import 'dart:io';
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';

// The SoundFont file chosen, as music_synth's key sampler: parsing it takes
// seconds and a worker isolate, so the latest file stays open. Keep this
// datasource a singleton.
class SoundFontDatasource {
  SoundFontDatasource();

  String? _path;
  SoundFontKeySampler? _sampler;
  List<SynthInstrumentEntity> _instruments = const [];

  // Parses the file unless it is the one already open. A file that fails to
  // parse leaves the one open before in place.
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

  // Keys the instrument has no sound for are null.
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
