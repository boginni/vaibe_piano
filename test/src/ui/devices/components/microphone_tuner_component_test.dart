import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/ui/devices/components/microphone_tuner_component.dart';

void main() {
  Future<void> pump(WidgetTester tester, HeardPitchEntity? pitch) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: Scaffold(
            body: MicrophoneTunerComponent(
              pitch: pitch,
              noteNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
            ),
          ),
        ),
      );

  testWidgets('given an A a little sharp '
      'when shown '
      'then it names the note, its frequency and how sharp', (tester) async {
    await pump(
      tester,
      const HeardPitchEntity(frequency: 445, note: 69, cents: 19.6),
    );

    expect(find.text('A4'), findsOneWidget);
    expect(find.text('445.0 Hz'), findsOneWidget);
    expect(find.text('+20 cents'), findsOneWidget);
    expect(find.text('Sharp'), findsOneWidget);
  });

  testWidgets('given silence '
      'when shown '
      'then it asks for a note', (tester) async {
    await pump(tester, null);

    expect(find.text('Play a note to see its pitch'), findsOneWidget);
  });
}
