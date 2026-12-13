import 'package:flutter/material.dart';

import 'package:app_l10n/app_l10n.dart';

import '../../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../../settings/components/settings_instruments_component.dart';
import '../../../sound/components/sound_channel_menu_component.dart';
import '../../../sound/pages/sound_channel_controls_page.dart';
import '../../controllers/shell_controller.dart';

class SettingsInstrumentsPage extends StatelessWidget {
  const SettingsInstrumentsPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final sound = controller.soundController;

    return SettingsInstrumentsComponent(
      soundStore: sound.store,
      microphoneStore: controller.microphoneInputController.store,
      songStore: controller.playAlongController.store,
      onMatch: controller.practiceController.setMatchInstrument,
      soundMenu: SoundChannelMenuComponent(
        soundStore: sound.store,
        channel: SynthChannelEntity.input,
        onSelect: sound.selectPlayerSound,
        onChooseSoundFont: () => controller.hotKeysController
            .pickAndOpenSoundFont(label: context.l10n.soundfonts),
        onUseSoundFont: controller.hotKeysController.openSoundFont,
      ),
      soundControls: ({required enabled}) => SoundChannelControlsPage(
        controller: sound,
        channel: SynthChannelEntity.input,
        enabled: enabled,
      ),
    );
  }
}
