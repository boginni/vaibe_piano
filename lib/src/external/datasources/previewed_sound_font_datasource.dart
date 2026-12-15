import 'dart:async';
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';
import 'package:platform_io/platform_io.dart';

import '../dto/models/key_sample_model.dart';
import '../stores/previewed_sound_font_store.dart';
import 'soloud_keys_datasource.dart';

/// Reads a SoundFont where it is and renders only the keys a preview plays,
/// so that hearing a sound is quick.
class PreviewedSoundFontDatasource {
  const PreviewedSoundFontDatasource(
    this.fileSystem,
    this.keys, {
    required this.store,
    this.lowest = 48,
    this.highest = 84,
  });

  final FileSystemDatasource fileSystem;
  final SoloudKeysDatasource keys;
  final PreviewedSoundFontStore store;
  final int lowest;
  final int highest;

  Future<List<SynthInstrumentEntity>> open(String path) async {
    await close();

    final sampler = SoundFontKeySampler(
      loadSoundFont: () async =>
          ByteData.sublistView(await fileSystem.readBytes(path)),
    );

    store
      ..sampler = sampler
      ..path = path;

    return sampler.instruments();
  }

  int sizeOf(String path) => fileSystem.stat(path)?.size ?? 0;

  Future<LoadedSoundModel> load(String id, SynthInstrumentEntity preset) =>
      store.loads[id] ??= _renderAndLoad(preset);

  Future<LoadedSoundModel> _renderAndLoad(SynthInstrumentEntity preset) async {
    final sampler = store.sampler;

    if (sampler == null) {
      throw StateError('No SoundFont is being previewed');
    }

    final rendered = await sampler.keySamples(
      preset,
      lowest: lowest,
      highest: highest,
    );

    return keys.loadSound(
      KeySampleModel.byKey(rendered, lowestKey: lowest),
      letRing: preset.percussion,
    );
  }

  void forgetFailedLoad(String id) =>
      unawaited(store.loads.remove(id)?.then((_) {}, onError: (_) {}));

  Future<void> close() async {
    final loads = [...store.loads.values];

    store.loads.clear();

    for (final load in loads) {
      unawaited(load.then(keys.disposeSound, onError: (_) {}));
    }

    await store.sampler?.dispose();
    store
      ..sampler = null
      ..path = null;
  }
}
