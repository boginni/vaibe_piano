import '../../../domain/dto/entities/recommended_sound_fonts/recommended_sound_font_entity.dart';
import '../../../domain/repositories/browser_repository.dart';
import '../../../domain/repositories/recommended_sound_fonts_repository.dart';
import 'recommended_sound_fonts_store.dart';

class RecommendedSoundFontsController {
  const RecommendedSoundFontsController(
    this.repository,
    this.browserRepository, {
    required this.store,
  });

  final RecommendedSoundFontsRepository repository;
  final BrowserRepository browserRepository;
  final RecommendedSoundFontsStore store;

  Future<void> load() async {
    if (store.state is RecommendedSoundFontsStoreSuccessState ||
        store.state is RecommendedSoundFontsStoreLoadingState) {
      return;
    }

    store.state = RecommendedSoundFontsStoreState.loading();

    final listResult = await repository.list();

    if (listResult.isFailure) {
      store.state = RecommendedSoundFontsStoreState.failure(listResult.failure);
      listResult.failure.throwError();
    }

    store.state = RecommendedSoundFontsStoreState.success(listResult.success);
  }

  Future<void> openWebsite(RecommendedSoundFontEntity soundFont) async {
    store.browserFailure = null;

    final openResult = await browserRepository.openWebsite(soundFont.website);

    if (openResult.isFailure) {
      store.browserFailure = openResult.failure;
      openResult.failure.throwError();
    }
  }
}
