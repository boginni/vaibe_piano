import 'package:flutter/material.dart';

import 'src/ui/app/app_dependencies.dart';
import 'src/ui/app/app_widget.dart';
import 'src/ui/app/controllers/app_controller.dart';
import 'src/ui/app/controllers/app_store.dart';
import 'src/ui/settings/controllers/settings_controller.dart';
import 'src/ui/settings/controllers/settings_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  AppDependencies.init();

  final SettingsStore settingsStore = AppDependencies.get();
  final store = AppStore();

  runApp(
    AppWidget(
      settingsStore: settingsStore,
      store: store,
      controller: AppController(
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        AppDependencies.get(),
        appRoutes: AppDependencies.get(),
        store: store,
        settingsController: SettingsController(
          AppDependencies.get(),
          store: settingsStore,
        ),
      ),
    ),
  );
}
