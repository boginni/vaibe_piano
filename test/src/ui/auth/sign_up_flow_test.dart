import 'dart:async';

import 'package:app_l10n/app_l10n.dart';
import 'package:custom_go_router/custom_go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:vaibe_piano/src/ui/app/app_dependencies.dart';
import 'package:vaibe_piano/src/ui/auth/routes/auth_action_route.dart';
import 'package:vaibe_piano/src/ui/auth/routes/email_verification_route.dart';
import 'package:vaibe_piano/src/ui/auth/routes/sign_up_route.dart';

void main() {
  testWidgets('given the offline server, which sends no email '
      'when an account is made '
      'then the page itself offers the link, and it leads back to the piano', (
    tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    AppDependencies.init();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const Scaffold(body: Text('Piano')),
        ),
        CustomGoRoute(config: SignUpRouteConfig()),
        CustomGoRoute(config: EmailVerificationRouteConfig()),
        CustomGoRoute(config: AuthActionRouteConfig()),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        routerConfig: router,
      ),
    );
    unawaited(router.push(SignUpRoute().toPath()));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    for (var i = 0; i < fields.evaluate().length; i++) {
      await tester.enterText(fields.at(i), i == 0 ? 'a@b.com' : 'Passw0rd!x');
    }
    await tester.tap(find.byType(FilledButton).first);
    await tester.pumpAndSettle(const Duration(seconds: 1));

    final link = find.widgetWithText(FilledButton, 'Verify your email');
    expect(link, findsOneWidget);
    await tester.tap(link);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Email verified'), findsOneWidget);
    expect(link, findsNothing);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Piano'), findsOneWidget);
  });
}
