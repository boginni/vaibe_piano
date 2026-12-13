import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import 'sound_menu_component.dart';
import '../controllers/sound_store.dart';

class SoundChannelMenuComponent extends StatelessWidget {
  const SoundChannelMenuComponent({
    super.key,
    required this.soundStore,
    required this.channel,
    required this.onSelect,
    required this.onChooseSoundFont,
    required this.onUseSoundFont,
  });

  final SoundStore soundStore;
  final SynthChannelEntity channel;
  final ValueChanged<SoundEntity> onSelect;
  final VoidCallback onChooseSoundFont;
  final ValueChanged<SoundFontEntity> onUseSoundFont;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: soundStore,
    builder: (context, child) {
      final state = soundStore.state;
      final ready = state is SoundStoreReadyState
          ? state.channels[channel]
          : null;
      return SoundMenuComponent(
        sounds: state is SoundStoreReadyState ? state.sounds : const [],
        current: ready?.current,
        loading: ready?.loadingSound != null,
        onSelect: ready == null ? null : onSelect,
        onChooseSoundFont: ready == null || soundStore.openingSoundFont
            ? null
            : onChooseSoundFont,
        soundFonts: state is SoundStoreReadyState ? state.soundFonts : const [],
        soundFont: state is SoundStoreReadyState ? state.openSoundFont : null,
        onUseSoundFont: ready == null || soundStore.openingSoundFont
            ? null
            : onUseSoundFont,
      );
    },
  );
}
