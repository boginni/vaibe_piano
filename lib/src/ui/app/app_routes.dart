import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../piano/piano_route.dart';

class AppRoutes {
  AppRoutes();

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: PianoRoute().toPath(),
      navigatorKey: navigatorKey,
      routes: [
        CustomGoRoute(
          config: PianoRouteConfig(),
        ),
      ],
    );
  }
}
