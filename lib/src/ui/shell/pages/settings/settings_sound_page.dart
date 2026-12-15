import 'package:flutter/material.dart';

import 'package:app_l10n/app_l10n.dart';

import '../../../settings/components/settings_output_component.dart';
import '../../../settings/components/settings_reverb_component.dart';
import '../../../settings/components/settings_section_component.dart';
import '../../../recommended_sound_fonts/components/recommended_sound_fonts_component.dart';
import '../../../settings/components/settings_sound_fonts_component.dart';
import '../../../settings/components/settings_state_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsSoundPage extends StatelessWidget {
  const SettingsSoundPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final outputs = controller.audioOutputController.store;
    final sound = controller.soundController;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SettingsSoundFontsComponent(
          store: sound.store,
          onUse: controller.soundFontController.use,
          onLetGo: controller.soundFontController.letGo,
          onChoose: () => controller.soundFontController.choose(
            label: context.l10n.soundfonts,
          ),
        ),
        const Divider(),
        SettingsSectionComponent(
          title: context.l10n.recommended_soundfonts,
          child: RecommendedSoundFontsComponent(
            store: controller.recommendedSoundFontsController.store,
            onOpen: controller.recommendedSoundFontsController.openWebsite,
          ),
        ),
        const Divider(),
        ListenableBuilder(
          listenable: outputs,
          builder: (context, child) {
            return SettingsOutputComponent(
              outputs: outputs.outputs,
              chosen: outputs.chosen,
              failure: outputs.failure,
              onOpen: outputs.listed
                  ? controller.audioOutputController.refresh
                  : null,
              onSelect: outputs.listed
                  ? (target, output) =>
                        controller.selectOutput(output, target: target)
                  : null,
            );
          },
        ),
        const Divider(),
        SettingsStateComponent(
          store: controller.settingsController.store,
          success: (settings) => SettingsReverbComponent(
            added: settings.reverbAdded,
            onAdded: controller.setReverbAdded,
          ),
        ),
      ],
    );
  }
}
