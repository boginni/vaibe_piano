import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/app/tray_menu_entity.dart';

import '../../../settings/components/settings_success_component.dart';
import '../../../settings/components/settings_state_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsGeneralPage extends StatelessWidget {
  const SettingsGeneralPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    return SettingsStateComponent(
      store: controller.settingsController.store,

      success: (settings) => SettingsSuccessComponent(
        settings: settings,
        onThemeMode: controller.settingsController.setThemeMode,
        onLanguage: controller.settingsController.setLanguage,
        onNaming: controller.setNaming,
        onEffects: controller.setEffects,
        onEffectStyle: controller.setEffectStyle,
        onEffectPace: controller.setEffectPace,
        onOnePanel: controller.layoutController.setOnePanel,
        onFastStart: controller.settingsController.setFastStart,
        onKeepOpen: (isOn) {
          final l10n = context.l10n;

          controller.setKeepOpen(
            isOn,
            trayMenu: TrayMenuEntity(
              tooltip: l10n.vaibe_piano,
              open: l10n.open_vaibe_piano,
              quit: l10n.quit_vaibe_piano,
            ),
          );
        },
      ),
    );
  }
}
