import '../../../domain/dto/entities/app/tray_menu_entity.dart';
import '../../../domain/repositories/tray_repository.dart';

class ShellTrayController {
  const ShellTrayController(this.repository);

  final TrayRepository repository;

  Future<void> follow({
    required bool shouldKeepOpen,
    required TrayMenuEntity menu,
  }) async {
    final result = shouldKeepOpen
        ? await repository.keepRunning(menu)
        : await repository.stopKeepingRunning();

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
