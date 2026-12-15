import '../../../domain/dto/entities/splash/day_part_enum.dart';
import '../../../domain/repositories/local_files_repository.dart';
import '../../../domain/repositories/open_with_repository.dart';
import '../../settings/controllers/settings_controller.dart';
import '../../sound/controllers/sound_controller.dart';
import 'splash_store.dart';

class SplashController {
  const SplashController(
    this.localFilesRepository,
    this.openWithRepository, {
    required this.store,
    required this.settingsController,
    required this.soundController,
    this.shortest = const Duration(milliseconds: 1200),
  });

  final LocalFilesRepository localFilesRepository;
  final OpenWithRepository openWithRepository;
  final SplashStore store;
  final SettingsController settingsController;
  final SoundController soundController;

  /// A sound that loads at once would make the greeting a flash.
  final Duration shortest;

  /// What is saved is read only once it is where it stays. Started to open
  /// a file ("Open with"), the app always starts quickly: the song comes
  /// first, the SoundFont after.
  Future<void> init() async {
    store.dayPart = DayPartEnum.at(DateTime.now());

    final prepareResult = await localFilesRepository.prepare();
    final launchResult = await openWithRepository.launchFile();
    final isOpeningFile =
        !launchResult.isFailure && launchResult.success != null;

    try {
      await settingsController.init();
    } finally {
      await (settingsController.settings.fastStart || isOpeningFile
          ? soundController.init()
          : _startWithLastUsedSoundFont());
    }

    if (prepareResult.isFailure) {
      prepareResult.failure.throwError();
    }

    if (launchResult.isFailure) {
      launchResult.failure.throwError();
    }
  }

  Future<void> _startWithLastUsedSoundFont() => Future.wait([
    soundController.init().then((_) => soundController.openLastUsedSoundFont()),
    Future<void>.delayed(shortest),
  ]);
}
