import 'package:custom_go_router/custom_go_router.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'routes/email_verification_route.dart';
import 'routes/one_time_code_route.dart';
import 'routes/password_recovery_route.dart';
import 'routes/sign_in_route.dart';
import 'routes/sign_up_route.dart';

/// The auth pages open over the shell, never in its place: the shell holds
/// the sound, the song and the devices, and going back to it must not build
/// them again.
class AppAuthNavigator implements AuthNavigator {
  const AppAuthNavigator();

  @override
  void openSignIn(BuildContext context) =>
      context.pushReplacementRoute(SignInRoute());

  @override
  void openSignUp(BuildContext context) => context.pushRoute(SignUpRoute());

  @override
  void openPasswordRecovery(BuildContext context) =>
      context.pushRoute(PasswordRecoveryRoute());

  @override
  void openOneTimeCode(BuildContext context) =>
      context.pushRoute(OneTimeCodeRoute());

  @override
  void openEmailVerification(BuildContext context) =>
      context.pushReplacementRoute(EmailVerificationRoute());

  @override
  void openHome(BuildContext context, AuthUserEntity user) {
    final router = GoRouter.of(context);

    while (router.canPop()) {
      router.pop();
    }
  }
}
