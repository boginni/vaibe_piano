import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../../../settings/components/settings_dialog_component.dart';
import '../../../settings/controllers/settings_tab_enum.dart';
import '../../controllers/shell_controller.dart';
import 'settings_account_page.dart';
import 'settings_general_page.dart';
import 'settings_metronome_page.dart';
import 'settings_hot_keys_page.dart';
import 'settings_instruments_page.dart';
import 'settings_input_page.dart';
import 'settings_sound_page.dart';
import 'settings_local_files_page.dart';
import 'settings_about_page.dart';

/// The computer's keys play on while it is open, to hear what is set.
class ShellSettingsPage extends StatelessWidget {
  const ShellSettingsPage({
    super.key,
    required this.controller,
    required this.onKeyEvent,
    required this.onOpenRoute,
  });

  final ShellController controller;
  final FocusOnKeyEventCallback onKeyEvent;
  final ValueChanged<AppRoute> onOpenRoute;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: onKeyEvent,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          controller.store,
          controller.settingsController.store,
        ]),
        builder: (context, child) {
          return SettingsDialogComponent(
            tab: controller.store.settingsTab,
            onTab: controller.showSettingsTab,
            child: switch (controller.store.settingsTab) {
              SettingsTabEnum.account => SettingsAccountPage(
                controller: controller,
                onOpenRoute: onOpenRoute,
              ),
              SettingsTabEnum.general => SettingsGeneralPage(
                controller: controller,
              ),
              SettingsTabEnum.metronome => SettingsMetronomePage(
                controller: controller,
              ),
              SettingsTabEnum.hotKeys => SettingsHotKeysPage(
                controller: controller,
              ),
              SettingsTabEnum.instruments => SettingsInstrumentsPage(
                controller: controller,
              ),
              SettingsTabEnum.input => SettingsInputPage(
                controller: controller,
              ),
              SettingsTabEnum.sound => SettingsSoundPage(
                controller: controller,
              ),
              SettingsTabEnum.localFiles => SettingsLocalFilesPage(
                controller: controller,
              ),
              SettingsTabEnum.about => SettingsAboutPage(
                controller: controller,
              ),
            },
          );
        },
      ),
    );
  }
}
