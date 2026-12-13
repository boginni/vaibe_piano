import 'package:flutter/material.dart';

import 'package:app_l10n/app_l10n.dart';

import '../../../about/components/about_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsAboutPage extends StatelessWidget {
  const SettingsAboutPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    return AboutComponent(
      store: controller.aboutController.store,
      onLicences: () => showLicensePage(
        context: context,
        applicationName: context.l10n.vaibe_piano,
        applicationVersion: controller.aboutController.store.info?.version,
      ),
    );
  }
}
