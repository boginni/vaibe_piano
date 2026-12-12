import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart' hide ShellRoute;

import '../auth/routes/auth_action_route.dart';
import '../auth/routes/email_verification_route.dart';
import '../auth/routes/one_time_code_route.dart';
import '../auth/routes/password_recovery_route.dart';
import '../auth/routes/password_reset_route.dart';
import '../auth/routes/sign_in_route.dart';
import '../auth/routes/sign_up_route.dart';
import '../shell/shell_route.dart';
import '../splash/splash_route.dart';

class AppRoutes {
  AppRoutes();

  GoRouter? _router;

  final navigatorKey = GlobalKey<NavigatorState>();

  GoRouter get routes {
    return _router ??= GoRouter(
      initialLocation: SplashRoute().toPath(),
      navigatorKey: navigatorKey,
      routes: [
        CustomGoRoute(config: SplashRouteConfig()),
        CustomGoRoute(config: ShellRouteConfig()),
        CustomGoRoute(config: SignInRouteConfig()),
        CustomGoRoute(config: SignUpRouteConfig()),
        CustomGoRoute(config: PasswordRecoveryRouteConfig()),
        CustomGoRoute(config: PasswordResetRouteConfig()),
        CustomGoRoute(config: EmailVerificationRouteConfig()),
        CustomGoRoute(config: OneTimeCodeRouteConfig()),
        CustomGoRoute(config: AuthActionRouteConfig()),
      ],
    );
  }
}
