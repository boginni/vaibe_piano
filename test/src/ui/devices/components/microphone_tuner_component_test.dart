import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/ui/devices/components/microphone_tuner_component.dart';

void main() {
  Future<void> pumpAll(WidgetTester tester, List<HeardPitchEntity> pitches) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppL10n.localizationsDelegates,
          supportedLocales: AppL10n.supportedLocales,
          home: Scaffold(
            body: MicrophoneTunerComponent(
              pitches: pitches,
              noteNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
            ),
          ),
        ),
      );

  Future<void> pump(WidgetTester tester, HeardPitchEntity? pitch) =>
      pumpAll(tester, [?pitch]);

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

  for (final compact in [false, true]) {
    testWidgets('given the ${compact ? 'compact ' : ''}tuner '
        'when it goes from silence to three notes, one held on a key '
        'then it keeps its size, the first note large', (tester) async {
      Future<Size> sizeWith(List<HeardPitchEntity> pitches) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppL10n.localizationsDelegates,
            supportedLocales: AppL10n.supportedLocales,
            home: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: 240,
                  child: MicrophoneTunerComponent(
                    pitches: pitches,
                    noteNames: const ['C', 'D', 'E', 'F', 'G', 'A', 'B'],
                    compact: compact,
                  ),
                ),
              ),
            ),
          ),
        );
        return tester.getSize(find.byType(Card));
      }

      final silent = await sizeWith(const []);
      final three = await sizeWith(const [
        HeardPitchEntity(frequency: 246.9, note: 59, cents: -1),
        HeardPitchEntity(
          frequency: 494.5,
          note: 71,
          cents: 2.2,
          strength: 0.4,
        ),
        HeardPitchEntity(frequency: 261.6, note: 60, cents: 0),
      ]);

      expect(three, silent);
      expect(find.text('B3'), findsOneWidget);
    });
  }
}
