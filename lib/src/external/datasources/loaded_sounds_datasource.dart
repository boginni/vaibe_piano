import 'dart:async';

import 'package:music_synth/music_synth.dart';

import '../../domain/dto/entities/instrument_view/piano_key_entity.dart';
import '../../domain/dto/entities/sound/sound_entity.dart';
import '../dto/models/key_sample_model.dart';
import '../stores/loaded_sounds_store.dart';
import 'soloud_keys_datasource.dart';
import 'soundfont_datasource.dart';

/// A sound is loaded once however many channels play it, and freed when
/// nothing needs it.
class LoadedSoundsDatasource {
  const LoadedSoundsDatasource(
    this.keys,
    this.soundFont,
    this.synthPiano, {
    required this.store,
  });

  final SoloudKeysDatasource keys;
  final SoundFontDatasource soundFont;
  final KeySampler synthPiano;
  final LoadedSoundsStore store;

  Future<LoadedSoundModel> load(SoundEntity sound) =>
      store.loads[store.loadKeyOf(sound)] ??= _renderAndLoad(sound);

  Future<LoadedSoundModel> _renderAndLoad(SoundEntity sound) async {
    final preset = store.soundFontSounds.presets[sound.id];

    if (preset == null && sound != SoundEntity.synthPiano) {
      throw ArgumentError.value(sound.id, 'sound', 'Unknown');
    }

    final rendered = preset == null
        ? await synthPiano.keySamples(
            SimpleKeySampler.piano,
            lowest: PianoKeyEntity.lowest,
            highest: PianoKeyEntity.highest,
          )
        : await soundFont.render(
            preset,
            PianoKeyEntity.lowest,
            PianoKeyEntity.highest,
          );

    return keys.loadSound(
      KeySampleModel.byKey(rendered, lowestKey: PianoKeyEntity.lowest),
      letRing: preset?.percussion ?? false,
    );
  }

  void forgetFailedLoad(String loadKey) =>
      unawaited(store.loads.remove(loadKey)?.then((_) {}, onError: (_) {}));

  void freeIfUnused(String loadKey) {
    if (store.isInUse(loadKey)) {
      return;
    }

    final load = store.loads.remove(loadKey);

    unawaited(load?.then(keys.disposeSound, onError: (_) {}));
  }

  void freeAfterFadeIfUnused(String loadKey) =>
      Timer(SoloudKeysChannel.fadeTime * 2, () => freeIfUnused(loadKey));
}
