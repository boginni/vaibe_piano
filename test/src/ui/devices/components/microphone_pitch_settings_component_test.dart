import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_detection_method_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_settings_entity.dart';
import 'package:vaibe_piano/src/ui/devices/components/microphone_pitch_settings_component.dart';

void main() {
  Future<List<PitchSettingsEntity>> pump(
    WidgetTester tester,
    PitchSettingsEntity settings,
  ) async {
    final changes = <PitchSettingsEntity>[];
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: Scaffold(
          body: MicrophonePitchSettingsComponent(
            settings: settings,
            onChanged: changes.add,
          ),
        ),
      ),
    );
    return changes;
  }

  testWidgets('given the defaults when autocorrelation is picked '
      'then only the method changes', (tester) async {
    final changes = await pump(tester, const PitchSettingsEntity());

    await tester.tap(find.text('Autocorrelation'));

    expect(
      changes.single,
      const PitchSettingsEntity().copyWith(
        method: PitchDetectionMethodEnum.autocorrelation,
      ),
    );
  });

  testWidgets('given the jumps rule off '
      'then it reads off and its readings slider is disabled, '
      'and a reset brings the defaults back', (tester) async {
    final changes = await pump(
      tester,
      const PitchSettingsEntity().copyWith(maxJumpCents: 0),
    );

    final sliders = tester.widgetList<Slider>(find.byType(Slider)).toList();
    expect(sliders[5].onChanged, isNull);

    await tester.tap(find.text('Reset to defaults'));
    expect(changes.single, const PitchSettingsEntity());
  });

  testWidgets('given one note at a time '
      'when set to hear several '
      'then the weakest note rule shows', (tester) async {
    await pump(tester, const PitchSettingsEntity());
    expect(find.text('Weakest note'), findsNothing);

    await pump(tester, const PitchSettingsEntity(maxNotes: 3));
    expect(find.text('Weakest note'), findsOneWidget);
  });
}
