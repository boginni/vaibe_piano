import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/settings_tab_extensions.dart';
import '../controllers/settings_tab_enum.dart';
import 'settings_navigation_component.dart';

class SettingsDialogComponent extends StatelessWidget {
  const SettingsDialogComponent({
    super.key,
    required this.tab,
    required this.onTab,
    required this.children,
  });

  final SettingsTabEnum tab;
  final ValueChanged<SettingsTabEnum> onTab;

  // The tab's.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Dialog(
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.all(32),
    // One size for every tab, so that nothing moves from one to another.
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 920, maxHeight: 720),
      child: SizedBox.expand(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 220,
              child: SettingsNavigationComponent(tab: tab, onTab: onTab),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 16, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            tab.label(context),
                            style: context.textTheme.headlineSmall,
                          ),
                        ),
                        IconButton(
                          tooltip: context.l10n.close,
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      key: ValueKey(tab),
                      padding: const EdgeInsets.fromLTRB(28, 8, 28, 28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: children,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
