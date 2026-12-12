import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  runApp(
    AppWidget(
      settingsStore: AppDependencies.get(),
      sandboxInbox: AppDependencies.get(),
      controller: AppController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        appRoutes: AppDependencies.get(),
      ),
    ),
  );
}
