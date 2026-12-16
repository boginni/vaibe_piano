import 'dart:ui' show AppExitResponse;

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/ui/app/app_routes.dart';
import 'package:vaibe_piano/src/ui/app/app_widget.dart';
import 'package:vaibe_piano/src/ui/app/controllers/app_controller.dart';
import 'package:vaibe_piano/src/ui/app/controllers/app_store.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_controller.dart';
import 'package:vaibe_piano/src/ui/settings/controllers/settings_store.dart';

import '../../fakes/fake_repositories.dart';

class _Routes implements AppRoutes {
  @override
  final navigatorKey = GlobalKey<NavigatorState>();

  @override
  late final GoRouter routes = GoRouter(
    navigatorKey: navigatorKey,
    routes: [
      GoRoute(path: '/', builder: (context, state) => const Text('Playing')),
    ],
  );
}

class _Sound extends FakeSoundRepository {
  bool stopped = false;

  @override
  Result<void> stop() {
    stopped = true;

    return const Result.success();
  }
}

void main() {
  late _Sound sound;
  late FakeSettingsRepository settings;

  Future<void> pumpApp(WidgetTester tester, {required bool keepOpen}) async {
    sound = _Sound();
    settings = FakeSettingsRepository();
    final store = AppStore();
    final settingsStore = SettingsStore()
      ..state = SettingsStoreState.success(SettingsEntity(keepOpen: keepOpen));

    await tester.pumpWidget(
      AppWidget(
        store: store,
        settingsStore: settingsStore,
        controller: AppController(
          FakeSynthRepository(),
          FakeMidiInputRepository(),
          FakeMetronomeRepository(),
          sound,
          appRoutes: _Routes(),
          store: store,
          settingsController: SettingsController(
            settings,
            store: settingsStore,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('given the window closes as usual '
      'when it is closed '
      'then it goes without a word', (tester) async {
    await pumpApp(tester, keepOpen: false);

    final response = await tester.binding.handleRequestAppExit();

    expect(response, AppExitResponse.exit);
    expect(sound.stopped, isTrue);
  });

  testWidgets('given the app kept open '
      'when the window is closed by accident, twice, then on purpose '
      'then it asks once and plays on, and quits only when told', (
    tester,
  ) async {
    await pumpApp(tester, keepOpen: true);

    final first = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    expect(find.text('Quit Vaibe Piano?'), findsOneWidget);
    expect(
      await tester.binding.handleRequestAppExit(),
      AppExitResponse.cancel,
    );
    await tester.pumpAndSettle();
    expect(find.text('Quit Vaibe Piano?'), findsOneWidget);
    await tester.tap(find.text('Keep open'));
    await tester.pumpAndSettle();
    expect(await first, AppExitResponse.cancel);
    expect(sound.stopped, isFalse);

    final second = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();
    expect(await second, AppExitResponse.exit);
    expect(sound.stopped, isTrue);
  });

  testWidgets('given the app kept open '
      'when the player quits with "Don\'t ask again" ticked '
      'then it quits and the next close asks nothing', (tester) async {
    await pumpApp(tester, keepOpen: true);

    final first = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text("Don't ask again"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quit'));
    await tester.pumpAndSettle();

    expect(await first, AppExitResponse.exit);
    expect(settings.saved.single.keepOpen, isFalse);
    expect(await tester.binding.handleRequestAppExit(), AppExitResponse.exit);
  });

  testWidgets('given "Don\'t ask again" ticked '
      'when the player keeps the app open '
      'then the setting stays as it was', (tester) async {
    await pumpApp(tester, keepOpen: true);

    final first = tester.binding.handleRequestAppExit();
    await tester.pumpAndSettle();
    await tester.tap(find.text("Don't ask again"));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep open'));
    await tester.pumpAndSettle();

    expect(await first, AppExitResponse.cancel);
    expect(settings.saved, isEmpty);
  });
}
