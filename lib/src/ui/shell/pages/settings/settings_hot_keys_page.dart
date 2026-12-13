import 'package:flutter/material.dart';

import '../../../app/extensions/note_naming_extensions.dart';
import '../../../settings/components/settings_hot_keys_component.dart';
import '../../../settings/components/settings_state_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsHotKeysPage extends StatelessWidget {
  const SettingsHotKeysPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final shortcuts = controller.midiShortcutsController;
    final sound = controller.soundController;

    return SettingsStateComponent(
      store: controller.settingsController.store,
      success: (settings) => SettingsHotKeysComponent(
        shortcutsStore: shortcuts.store,
        soundStore: sound.store,
        presetsStore: sound.soundPresetsController.store,
        noteNames: controller.settingsController.settings.naming.noteNames(
          context,
        ),
        onLearn: shortcuts.learn,
        onClear: shortcuts.clear,
        onAddSound: controller.hotKeysController.addSoundShortcut,
        onChangeSound: controller.hotKeysController.changeSoundShortcut,
        onRemoveSound: controller.hotKeysController.removeSoundShortcut,
        keepLoaded: settings.keepSoundsLoaded,
        onKeepLoaded: controller.hotKeysController.setKeepSoundsLoaded,
      ),
    );
  }
}
