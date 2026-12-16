import 'theme/instrument_colors.dart';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../domain/dto/entities/settings/settings_entity.dart';
import '../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../settings/controllers/settings_store.dart';
import 'components/app_quit_dialog_component.dart';
import 'controllers/app_controller.dart';
import 'controllers/app_store.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
    required this.settingsStore,
    required this.store,
  });

  final AppController controller;
  final SettingsStore settingsStore;
  final AppStore store;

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

  /// Everything plays on while it asks.
  Future<bool> confirmQuit() async {
    final navigator = widget.controller.appRoutes.navigatorKey.currentContext;

    if (!settings.keepOpen || navigator == null) {
      return true;
    }

    if (widget.store.askingToQuit) {
      return false;
    }

    widget.store.askingToQuit = true;
    widget.controller.setDontAskAgain(false);

    try {
      final quit =
          await showDialog<bool>(
            context: navigator,
            builder: (context) {
              return AppQuitDialogComponent(
                store: widget.store,
                onDontAskAgain: widget.controller.setDontAskAgain,
              );
            },
          ) ??
          false;

      if (quit) {
        await widget.controller.quitConfirmed();
      }

      return quit;
    } finally {
      widget.store.askingToQuit = false;
    }
  }

  Future<AppExitResponse> onExitRequested() async {
    if (!await confirmQuit()) {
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
