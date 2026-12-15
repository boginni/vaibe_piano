import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/failures/browser_failure.dart';
import 'package:vaibe_piano/src/domain/failures/recommended_sound_fonts_failure.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_controller.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeRecommendedSoundFontsRepository repository;
  late FakeBrowserRepository browser;
  late RecommendedSoundFontsStore store;
  late RecommendedSoundFontsController controller;

  setUp(() {
    repository = FakeRecommendedSoundFontsRepository();
    browser = FakeBrowserRepository();
    store = RecommendedSoundFontsStore();
    controller = RecommendedSoundFontsController(
      repository,
      browser,
      store: store,
    );
  });

  test('given the list not asked for yet '
      'when it is loaded twice '
      'then it is asked for once and shown', () async {
    await controller.load();
    await controller.load();

    expect(repository.lists, 1);
    expect(
      (store.state as RecommendedSoundFontsStoreSuccessState)
          .recommended
          .soundFonts
          .single
          .title,
      'GeneralUser GS',
    );
  });

  test('given the app offline '
      'when the list is loaded, then loaded again '
      'then the failure is shown, and it is asked for again', () async {
    repository.recommended = const Result.failure(
      RecommendedSoundFontsFailure(
        'offline',
        StackTrace.empty,
        isOffline: true,
      ),
    );

    await expectLater(
      controller.load(),
      throwsA(isA<RecommendedSoundFontsFailure>()),
    );
    expect(store.state, isA<RecommendedSoundFontsStoreFailureState>());

    repository.recommended = FakeRecommendedSoundFontsRepository().recommended;
    await controller.load();

    expect(repository.lists, 2);
    expect(store.state, isA<RecommendedSoundFontsStoreSuccessState>());
  });

  test('given the list '
      'when a SoundFont is opened '
      'then its website opens in the browser', () async {
    await controller.load();
    final soundFont = (store.state as RecommendedSoundFontsStoreSuccessState)
        .recommended
        .soundFonts
        .single;

    await controller.openWebsite(soundFont);

    expect(browser.opened, ['https://example.com/generaluser']);
    expect(store.browserFailure, isNull);
  });

  test('given no browser '
      'when a SoundFont is opened '
      'then the failure is shown', () async {
    await controller.load();
    browser.opening = const Result.failure(
      BrowserFailure('no browser', StackTrace.empty),
    );

    await expectLater(
      controller.openWebsite(
        (store.state as RecommendedSoundFontsStoreSuccessState)
            .recommended
            .soundFonts
            .single,
      ),
      throwsA(isA<BrowserFailure>()),
    );

    expect(store.browserFailure, isA<BrowserFailure>());
  });
}
