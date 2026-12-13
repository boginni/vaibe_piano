import 'dart:io';
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';

import '../stores/open_sound_font_store.dart';

class SoundFontDatasource {
  const SoundFontDatasource({required this.store});

  final OpenSoundFontStore store;

  Future<List<SynthInstrumentEntity>> open(String path) async {
    if (path == store.path && store.sampler != null) {
      return store.instruments;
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

    await store.sampler?.dispose();
    store
      ..sampler = sampler
      ..instruments = instruments
      ..path = path;

    return instruments;
  }

  Future<List<KeySampleEntity?>> render(
    SynthInstrumentEntity instrument,
    int lowest,
    int highest,
  ) {
    final sampler = store.sampler;

    if (sampler == null) {
      throw StateError('The SoundFont is not open');
    }

    return sampler.keySamples(instrument, lowest: lowest, highest: highest);
  }
}
