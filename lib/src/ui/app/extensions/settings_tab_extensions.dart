import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../settings/controllers/settings_tab_enum.dart';

extension SettingsTabL10n on SettingsTabEnum {
  String label(BuildContext context) => switch (this) {
    SettingsTabEnum.account => context.l10n.account,
    SettingsTabEnum.general => context.l10n.general,
    SettingsTabEnum.metronome => context.l10n.metronome,
    SettingsTabEnum.hotKeys => context.l10n.hot_keys,
    SettingsTabEnum.instruments => context.l10n.instruments,
    SettingsTabEnum.input => context.l10n.input,
    SettingsTabEnum.sound => context.l10n.sound,
    SettingsTabEnum.localFiles => context.l10n.local_files,
    SettingsTabEnum.about => context.l10n.about,
  };

  IconData get icon => switch (this) {
    SettingsTabEnum.account => Icons.person_outline,
    SettingsTabEnum.general => Icons.tune,
    SettingsTabEnum.metronome => Icons.av_timer,
    SettingsTabEnum.hotKeys => Icons.bolt_outlined,
    SettingsTabEnum.instruments => Icons.piano,
    SettingsTabEnum.input => Icons.settings_input_component_outlined,
    SettingsTabEnum.sound => Icons.volume_up_outlined,
    SettingsTabEnum.localFiles => Icons.folder_outlined,
    SettingsTabEnum.about => Icons.info_outline,
  };
}
