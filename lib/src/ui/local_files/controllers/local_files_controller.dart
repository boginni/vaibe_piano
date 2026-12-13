import '../../../domain/dto/entities/local_files/local_folder_enum.dart';
import '../../../domain/repositories/local_files_repository.dart';
import 'local_files_store.dart';

class LocalFilesController {
  const LocalFilesController(this.repository, {required this.store});

  final LocalFilesRepository repository;
  final LocalFilesStore store;

  Future<void> init() async {
    final result = await repository.folders();

    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }

    store.folders = result.success;
  }

  Future<void> open(LocalFolderEnum folder) async {
    store.failure = null;
    final result = await repository.open(folder);

    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
  }
}
