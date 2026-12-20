import 'package:flutter/material.dart';

import '../../../app/extensions/note_naming_extensions.dart';
import '../../../settings/components/settings_input_component.dart';
import '../../../settings/components/settings_pitch_detection_component.dart';
import '../../../settings/components/settings_state_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsInputPage extends StatelessWidget {
  const SettingsInputPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final midiInput = controller.midiInputController;
    final microphone = controller.microphoneInputController;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        SettingsStateComponent(
          store: controller.settingsController.store,
          success: (settings) => SettingsInputComponent(
            computerKeyboard: settings.computerKeyboard,
            midiStore: midiInput.store,
            microphoneStore: microphone.store,
            onComputerKeyboard: controller.setComputerKeyboard,
            onConnect: midiInput.connect,
            onDisconnect: midiInput.disconnect,
            onPitchDetection: (isOn) =>
                controller.setMicrophone(isListening: isOn),
          ),
        ),
        const Divider(),
        SettingsPitchDetectionComponent(
          store: microphone.store,
          tunerStore: microphone.tunerStore,
          noteNames: controller.settingsController.settings.naming.noteNames(
            context,
          ),
          onOpenMicrophones: microphone.refresh,
          onSelectMicrophone: controller.selectMicrophone,
          onToggleFineTuning: microphone.togglePitchSettings,
          onSettings: microphone.setPitchSettings,
        ),
      ],
    );
  }
}
