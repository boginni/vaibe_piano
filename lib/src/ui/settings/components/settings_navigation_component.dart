import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/settings_tab_extensions.dart';
import '../controllers/settings_tab_enum.dart';

class SettingsNavigationComponent extends StatelessWidget {
  const SettingsNavigationComponent({
    super.key,
    required this.tab,
    required this.onTab,
  });

  final SettingsTabEnum tab;
  final ValueChanged<SettingsTabEnum> onTab;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.colorScheme.surfaceContainerLow,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Text(
              context.l10n.settings,
              style: context.textTheme.titleLarge,
            ),
          ),

          for (final tab in SettingsTabEnum.values)
            ListTile(
              dense: true,
              shape: const StadiumBorder(),
              selected: tab == this.tab,
              selectedColor: context.colorScheme.onSecondaryContainer,
              selectedTileColor: context.colorScheme.secondaryContainer,
              leading: Icon(tab.icon, size: 20),
              title: Text(tab.label(context)),
              onTap: () => onTab(tab),
            ),
        ],
      ),
    );
  }
}
