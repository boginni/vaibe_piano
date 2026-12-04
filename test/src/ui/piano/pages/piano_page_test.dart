import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/audio_output_store.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_controller.dart';
import 'package:vaibe_piano/src/ui/devices/controllers/midi_input_store.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_controller.dart';
import 'package:vaibe_piano/src/ui/metronome/controllers/metronome_store.dart';
import 'package:vaibe_piano/src/ui/piano/controllers/piano_controller.dart';
import 'package:vaibe_piano/src/ui/piano/controllers/piano_store.dart';
import 'package:vaibe_piano/src/ui/piano/pages/piano_page.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakePianoRepository piano;
  late FakeMetronomeRepository metronome;

  Future<void> pumpPage(WidgetTester tester) async {
    piano = FakePianoRepository();
    metronome = FakeMetronomeRepository();
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: PianoPage(
          controller: PianoController(
            FakeSoundRepository(),
            piano,
            store: PianoStore(),
            midiInputController: MidiInputController(
              FakeMidiInputRepository(),
              store: MidiInputStore(),
            ),
            audioOutputController: AudioOutputController(
              FakeAudioOutputRepository(),
              store: AudioOutputStore(),
            ),
            metronomeController: MetronomeController(
              metronome,
              store: MetronomeStore(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('given a ready piano '
      'when it opens '
      'then it explains how to play', (tester) async {
    await pumpPage(tester);

    expect(find.textContaining('Play your MIDI keyboard'), findsOneWidget);
    expect(find.text('Synth piano'), findsOneWidget);
  });

  testWidgets('given a ready piano '
      'when A is pressed on the computer keyboard '
      'then middle C plays and is shown', (tester) async {
    await pumpPage(tester);

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
    );
    await tester.pump();

    expect((piano.performed.single as NoteOn).note, 60);
    expect(find.text('C4'), findsOneWidget);

    await tester.sendKeyUpEvent(
      LogicalKeyboardKey.keyA,
      physicalKey: PhysicalKeyboardKey.keyA,
    );
    expect(piano.performed.last, isA<NoteOff>());
  });

  testWidgets('given a ready piano '
      'when M is pressed '
      'then the metronome starts', (tester) async {
    await pumpPage(tester);

    await tester.sendKeyDownEvent(
      LogicalKeyboardKey.keyM,
      physicalKey: PhysicalKeyboardKey.keyM,
    );
    await tester.pump();

    expect(metronome.running, isTrue);
    expect(find.byTooltip('Stop metronome (M)'), findsOneWidget);
  });
}
