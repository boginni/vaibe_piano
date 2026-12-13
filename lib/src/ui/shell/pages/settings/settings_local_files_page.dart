import 'package:flutter/material.dart';

import '../../../local_files/components/local_files_component.dart';
import '../../controllers/shell_controller.dart';

class SettingsLocalFilesPage extends StatelessWidget {
  const SettingsLocalFilesPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    return LocalFilesComponent(
      store: controller.localFilesController.store,
      onOpen: controller.localFilesController.open,
    );
  }
}
