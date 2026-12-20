import 'dart:ui' show AppExitResponse;

import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/settings_entity.dart';
import 'package:vaibe_piano/src/ui/app/app_routes.dart';
import 'package:vaibe_piano/src/ui/app/app_widget.dart';
import 'package:vaibe_piano/src/ui/app/controllers/app_controller.dart';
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
  Future<Result<void>> stop() async {
    stopped = true;

    return const Result.success();
  }
}

void main() {
  late _Sound sound;
  late FakeTrayRepository tray;

  Future<void> pumpApp(WidgetTester tester, {required bool keepOpen}) async {
    sound = _Sound();
    tray = FakeTrayRepository()..hidingOnExit = keepOpen;

    await tester.pumpWidget(
      AppWidget(
        settingsStore: SettingsStore()
          ..state = SettingsStoreState.success(
            SettingsEntity(keepOpen: keepOpen),
          ),
        controller: AppController(
          FakeSynthRepository(),
          FakeMidiInputRepository(),
          FakeMetronomeRepository(),
          sound,
          tray,
          appRoutes: _Routes(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('given the window closes as usual '
      'when it is closed '
      'then the app quits, letting go of the sound', (tester) async {
    await pumpApp(tester, keepOpen: false);

    final response = await tester.binding.handleRequestAppExit();

    expect(response, AppExitResponse.exit);
    expect(sound.stopped, isTrue);
    expect(tray.hides, 0);
  });

  testWidgets('given the app kept running in the background '
      'when its window is closed '
      'then the window only hides and what plays goes on', (tester) async {
    await pumpApp(tester, keepOpen: true);

    final response = await tester.binding.handleRequestAppExit();

    expect(response, AppExitResponse.cancel);
    expect(tray.hides, 1);
    expect(sound.stopped, isFalse);
  });
}
