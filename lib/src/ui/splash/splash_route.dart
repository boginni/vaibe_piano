import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';

import '../app/app_dependencies.dart';
import '../settings/controllers/settings_controller.dart';
import '../sound/controllers/sound_choice_controller.dart';
import '../sound/controllers/sound_chord_preview_controller.dart';
import '../sound/controllers/sound_controller.dart';
import '../sound_presets/controllers/sound_presets_controller.dart';
import 'controllers/splash_controller.dart';
import 'controllers/splash_store.dart';
import 'pages/splash_page.dart';

class SplashRouteConfig extends AppRouteConfig {
  static const basePath = 'splash';

  @override
  final fullPath = '/$basePath';

  @override
  bool hasValidParams(Map<String, String> params, {Object? extra}) {
    return true;
  }

  @override
  AppRoute getRouteFromParams(Map<String, String> params) {
    return SplashRoute();
  }
}

class SplashRoute extends AppRoute {
  SplashRoute();

  late final store = SplashStore();

  @override
  String toPath() => Uri(
    path: '/${SplashRouteConfig.basePath}',
  ).toString();

  @override
  Widget toScreen({Object? extra}) {
    return SplashPage(
      controller: SplashController(
        AppDependencies.get(),
        AppDependencies.get(),
        store: store,
        settingsController: SettingsController(
          AppDependencies.get(),
          store: AppDependencies.get(),
        ),
        soundController: SoundController(
          AppDependencies.get(),
          AppDependencies.get(),
          store: AppDependencies.get(),
          soundPresetsController: SoundPresetsController(
            AppDependencies.get(),
            store: AppDependencies.get(),
          ),
          soundChoiceController: SoundChoiceController(
            AppDependencies.get(),
            AppDependencies.get(),
            store: AppDependencies.get(),
          ),
          chordPreviewController: SoundChordPreviewController(
            AppDependencies.get(),
          ),
        ),
      ),
    );
  }
}
