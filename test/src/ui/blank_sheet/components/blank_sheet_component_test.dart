import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/instrument_view_enum.dart';
import 'package:vaibe_piano/src/external/repositories/sheet_writing_repository_impl.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/components/blank_sheet_component.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_controller.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_cursor_store.dart';
import 'package:vaibe_piano/src/ui/blank_sheet/controllers/blank_sheet_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  testWidgets('given a blank sheet '
      'when a note is played and the sheet runs '
      'then the same buttons stay where they were, '
      'clear and export only enabled once something was played', (
    tester,
  ) async {
    final store = BlankSheetStore();
    final cursor = BlankSheetCursorStore();
    final scoreView = ScoreViewController(
      store: ScoreViewStore(),
      playback: ScorePlaybackStore(),
    );
    final controller = BlankSheetController(
      const SheetWritingRepositoryImpl(),
      FakeSessionExportRepository(),
      store: store,
      cursor: cursor,
      scoreView: scoreView,
    )..open(InstrumentViewEnum.piano, bpm: 120, beatsPerBar: 4);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(
          body: BlankSheetComponent(
            store: store,
            cursor: cursor,
            scoreView: scoreView,
            status: const SizedBox(),
            onAdvance: (_) {},
            onClear: () {},
            onExport: () {},
            onPause: () {},
            onOpenExports: () {},
          ),
        ),
      ),
    );

    List<(Offset, bool)> buttons() => [
      for (final element in find.byType(IconButton).evaluate())
        (
          tester.getCenter(find.byWidget(element.widget)),
          (element.widget as IconButton).onPressed != null,
        ),
    ];

    final before = buttons();
    expect([for (final (_, on) in before) on], [true, false, true, false]);

    controller.noteOn(60);
    await tester.pump();

    final after = buttons();
    expect(
      [for (final (at, _) in after) at],
      [for (final (at, _) in before) at],
    );
    expect([for (final (_, on) in after) on], [true, true, true, true]);
  });
}
