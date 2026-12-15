import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sound/sound_entity.dart';
import '../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../domain/dto/entities/sound/sound_font_preview_entity.dart';
import '../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../domain/failures/sound_font_failure.dart';
import '../../domain/failures/sound_load_failure.dart';
import '../../domain/repositories/sound_font_preview_repository.dart';
import '../datasources/previewed_sound_font_datasource.dart';
import '../datasources/soloud_keys_datasource.dart';
import '../dto/models/sound_font_sounds_model.dart';
import '../stores/previewed_sound_font_store.dart';

class SoundFontPreviewRepositoryImpl implements SoundFontPreviewRepository {
  const SoundFontPreviewRepositoryImpl(
    this.previewed,
    this.keys, {
    required this.store,
    this.channel = SynthChannelEntity.preview,
  });

  final PreviewedSoundFontDatasource previewed;
  final SoloudKeysDatasource keys;
  final PreviewedSoundFontStore store;
  final SynthChannelEntity channel;

  /// Its sounds as the menu would show them, without the synth piano, which
  /// isn't the SoundFont's.
  @override
  Future<Result<SoundFontPreviewEntity>> open(SoundFontEntity soundFont) async {
    keys.channel(channel.id, target: channel.output).clearSound();

    try {
      final instruments = await previewed.open(soundFont.path);
      final sounds = SoundFontSoundsModel.fromInstruments(instruments);

      store.sounds = sounds;

      return Result.success(
        SoundFontPreviewEntity(
          soundFont: soundFont,
          sizeInBytes: previewed.sizeOf(soundFont.path),
          sounds: [
            for (final sound in sounds.sounds)
              if (sound != SoundEntity.synthPiano) sound,
          ],
        ),
      );
    } catch (e, s) {
      await previewed.close();

      return Result.failure(SoundFontFailure(e, s));
    }
  }

  @override
  Future<Result<void>> prepare(SoundEntity sound) async {
    final preset = store.sounds.presets[sound.id];

    if (preset == null) {
      return Result.failure(
        SoundLoadFailure(
          sound,
          ArgumentError.value(sound.id),
          StackTrace.current,
        ),
      );
    }

    try {
      final loadedSound = await previewed.load(sound.id, preset);

      keys.channel(channel.id, target: channel.output).useSound(loadedSound);

      return const Result.success();
    } catch (e, s) {
      previewed.forgetFailedLoad(sound.id);

      return Result.failure(SoundLoadFailure(sound, e, s));
    }
  }

  @override
  Future<Result<void>> close() async {
    keys.channel(channel.id, target: channel.output).clearSound();
    store.sounds = const SoundFontSoundsModel.none();

    try {
      await previewed.close();

      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundFontFailure(e, s));
    }
  }
}
