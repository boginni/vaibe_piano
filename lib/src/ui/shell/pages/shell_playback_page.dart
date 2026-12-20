import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../sound/components/sound_instrument_cards_component.dart';
import '../components/shell_playback_panel_component.dart';
import '../../sound/components/sound_channel_controls_button_component.dart';
import '../../sound/components/sound_channel_menu_component.dart';
import '../../sound/pages/sound_channel_controls_page.dart';
import '../controllers/shell_controller.dart';

class ShellPlaybackPage extends StatelessWidget {
  const ShellPlaybackPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shell = controller.store;
    final playAlong = controller.playAlongController;
    final sound = controller.soundController;

    return ShellPlaybackPanelComponent(
      shellStore: shell,
      songStore: playAlong.store,
      sheetStore: playAlong.viewStore,
      onClose: controller.layoutController.togglePlaybackPanel,
      onSpeed: controller.songController.setSpeed,
      instruments: (instruments) => SoundInstrumentCardsComponent(
        instruments: instruments,
        soundStore: sound.store,
        songStore: playAlong.store,
        hiddenParts: playAlong.viewStore.state.hiddenParts,
        onShowPart: (part, isShown) =>
            playAlong.viewController.showPart(part, isShown: isShown),
        onMuted: (channel, isMuted) =>
            controller.songController.setMuted(channel, isMuted: isMuted),
        onVolume: (channel, volume) => sound.setControl(
          channel,
          SoundControlEnum.volume,
          volume,
        ),
        soundMenu: (channel) {
          return SoundChannelMenuComponent(
            soundStore: sound.store,
            channel: channel,
            onSelect: (choice) => sound.selectSound(channel, choice),
            onChooseSoundFont: () => controller.soundFontController.choose(
              label: l10n.soundfonts,
            ),
            onUseSoundFont: controller.soundFontController.use,
          );
        },
        soundControls: (channel, title) {
          return SoundChannelControlsButtonComponent(
            title: title,
            controls: SoundChannelControlsPage(
              controller: sound,
              channel: channel,
            ),
          );
        },
      ),
    );
  }
}
