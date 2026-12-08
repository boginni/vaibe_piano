import 'theme/instrument_colors.dart';

import 'dart:ui' show AppExitResponse;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'controllers/app_controller.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  late final AppLifecycleListener lifecycle;

  // Flutter's own colors, light or dark as the system is, and a color per
  // instrument of the song.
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
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.vaibe_piano,
      debugShowCheckedModeBanner: false,
      theme: theme,
      darkTheme: darkTheme,
      supportedLocales: AppL10n.supportedLocales,
      localizationsDelegates: AppL10n.localizationsDelegates,
      routerConfig: widget.controller.appRoutes.routes,
    );
  }
}
