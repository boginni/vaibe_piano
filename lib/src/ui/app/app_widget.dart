import 'theme/instrument_colors.dart';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../domain/dto/entities/settings/settings_entity.dart';
import '../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../settings/controllers/settings_store.dart';
import 'controllers/app_controller.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
    required this.settingsStore,
  });

  final AppController controller;
  final SettingsStore settingsStore;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final AppLifecycleListener lifecycle;

  final theme = ThemeData(extensions: const [InstrumentColors.light]);
  final darkTheme = ThemeData(
    brightness: Brightness.dark,
    extensions: const [InstrumentColors.dark],
  );

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onExitRequested: onExitRequested);
  }

  SettingsEntity get settings => switch (widget.settingsStore.state) {
    SettingsStoreSuccessState(:final settings) => settings,
    _ => const SettingsEntity(),
  };

  Future<AppExitResponse> onExitRequested() async {
    if (await widget.controller.hideInsteadOfQuitting()) {
      return AppExitResponse.cancel;
    }

    await widget.controller.close();

    return AppExitResponse.exit;
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: widget.settingsStore,
      builder: (context, state, child) {
        final settings = this.settings;

        final code = settings.language.code;

        return MaterialApp.router(
          onGenerateTitle: (context) {
            return context.l10n.vaibe_piano;
          },
          debugShowCheckedModeBanner: false,
          theme: theme,
          darkTheme: darkTheme,
          themeMode: switch (settings.themeMode) {
            ThemeModeEnum.system => ThemeMode.system,
            ThemeModeEnum.light => ThemeMode.light,
            ThemeModeEnum.dark => ThemeMode.dark,
          },
          locale: code == null ? null : Locale(code),
          supportedLocales: AppL10n.supportedLocales,
          localizationsDelegates: AppL10n.localizationsDelegates,
          routerConfig: widget.controller.appRoutes.routes,
          builder: (context, child) {
            return ColoredBox(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(child: child ?? const SizedBox.shrink()),
            );
          },
        );
      },
    );
  }
}
