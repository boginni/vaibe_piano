import 'theme/instrument_colors.dart';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:sandbox_auth_adapter/sandbox_auth_adapter.dart';

import '../../domain/dto/entities/settings/settings_entity.dart';
import '../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../auth/sandbox/app_sandbox_inbox.dart';
import '../settings/controllers/settings_store.dart';
import 'controllers/app_controller.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
    required this.settingsStore,
    required this.sandboxInbox,
  });

  final AppController controller;
  final SettingsStore settingsStore;
  final SandboxInboxController sandboxInbox;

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

  Future<AppExitResponse> onExitRequested() async {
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
        final settings = switch (state) {
          SettingsStoreSuccessState(:final settings) => settings,
          _ => const SettingsEntity(),
        };
        final code = settings.language.code;
        return MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.vaibe_piano,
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
          builder: (context, child) => AppSandboxInbox(
            controller: widget.sandboxInbox,
            router: widget.controller.appRoutes.routes,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
