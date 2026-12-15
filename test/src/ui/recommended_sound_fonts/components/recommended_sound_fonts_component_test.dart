import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/failures/recommended_sound_fonts_failure.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/components/recommended_sound_fonts_component.dart';
import 'package:vaibe_piano/src/ui/recommended_sound_fonts/controllers/recommended_sound_fonts_store.dart';

void main() {
  Future<void> pumpFailure(WidgetTester tester, {required bool offline}) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(
          body: RecommendedSoundFontsComponent(
            store: RecommendedSoundFontsStore()
              ..state = RecommendedSoundFontsStoreState.failure(
                RecommendedSoundFontsFailure(
                  'no list',
                  StackTrace.empty,
                  isOffline: offline,
                ),
              ),
            onOpen: (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('given the app offline '
      'when the recommended SoundFonts show '
      'then it says the player is offline', (tester) async {
    await pumpFailure(tester, offline: true);

    expect(
      find.text(
        "You're offline: the recommended SoundFonts come from the internet.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('given the list unreadable while online '
      'when the recommended SoundFonts show '
      'then it says they could not be had', (tester) async {
    await pumpFailure(tester, offline: false);

    expect(
      find.text('Could not get the recommended SoundFonts.'),
      findsOneWidget,
    );
  });
}
