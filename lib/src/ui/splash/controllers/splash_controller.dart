import '../../../domain/dto/entities/splash/day_part_enum.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import 'splash_store.dart';

class SplashController {
  const SplashController({
    required this.store,
    required this.settingsController,
    required this.soundController,
    this.shortest = const Duration(milliseconds: 1200),
  });

  final SplashStore store;
  final SettingsController settingsController;
  final SoundController soundController;

  // A sound that loads at once would make the greeting a flash.
  final Duration shortest;

  Future<void> init() async {
    store.dayPart = DayPartEnum.at(DateTime.now());
    final read = Future<void>.delayed(shortest);
    try {
      await Future.wait([settingsController.init(), soundController.init()]);
    } finally {
      await read;
    }
  }
}
