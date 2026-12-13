import '../../../domain/repositories/app_info_repository.dart';
import 'about_store.dart';

class AboutController {
  const AboutController(this.repository, {required this.store});

  final AppInfoRepository repository;
  final AboutStore store;

  Future<void> init() async {
    final result = await repository.read();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.info = result.success;
  }
}
