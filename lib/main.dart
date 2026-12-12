import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';
import 'src/ui/app/controllers/app_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  runApp(
    AppWidget(
      settingsStore: AppDependencies.get(),
      store: AppStore(),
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
