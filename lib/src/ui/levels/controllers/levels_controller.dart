import '../../../domain/repositories/level_repository.dart';
import 'levels_store.dart';

class LevelsController {
  const LevelsController(this.repository, {required this.store});

  final LevelRepository repository;
  final LevelsStore store;

  Future<void> init() {
    store.state = LevelsStoreState.loading();

    return refresh();
  }

  Future<void> refresh() async {
    final result = await repository.list();

    if (result.isFailure) {
      store.state = LevelsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = LevelsStoreState.success(result.success);
  }
}
