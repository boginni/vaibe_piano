import 'dart:ui' show FragmentProgram, ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/ui/effects/components/note_effects_widget.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effect_enum.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_controller.dart';
import 'package:vaibe_piano/src/ui/effects/controllers/note_effects_store.dart';

void main() {
  late NoteEffectsStore store;
  late NoteEffectsController controller;
  const boundary = Key('boundary');

  Future<void> pump(WidgetTester tester) async {
    store = NoteEffectsStore();
    controller = NoteEffectsController(
      FragmentProgram.fromAsset,
      store: store,
    );
    addTearDown(store.dispose);
    await tester.runAsync(controller.init);
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: RepaintBoundary(
          key: boundary,
          child: ColoredBox(
            color: Colors.black,
            child: NoteEffectsWidget(
              store: store,
              place: (note, size) => note == 60 ? size.center(.zero) : null,
              color: (entry) => entry.effect == NoteEffectEnum.wrong
                  ? Colors.red
                  : Colors.blue,
            ),
          ),
        ),
      ),
    );
  }

  Future<Color> middle(WidgetTester tester) async {
    final box = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(boundary),
    );
    final bytes = await tester.runAsync(() async {
      final image = await box.toImage();
      return (await image.toByteData(format: ImageByteFormat.rawRgba), image);
    });
    final (data, image) = bytes!;
    final i = (image.height ~/ 2 * image.width + image.width ~/ 2) * 4;
    return Color.fromARGB(
      255,
      data!.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
  }

  testWidgets('given the shaders loaded '
      'when a note is played, right then wrong '
      'then light of its color is drawn there', (tester) async {
    await pump(tester);
    expect(await middle(tester), const Color(0xFF000000));

    controller.noteOn(60, strength: 1);
    await tester.pump(const Duration(milliseconds: 16));
    final right = await middle(tester);
    expect(right.b, greaterThan(0.4));

    controller
      ..setEnabled(false)
      ..setEnabled(true)
      ..noteOn(60, strength: 1, isWrong: true);
    await tester.pump(const Duration(milliseconds: 16));
    final wrong = await middle(tester);
    expect(wrong.r, greaterThan(0.4));
    expect(wrong.b, lessThan(wrong.r));
    controller.setEnabled(false);
    await tester.pumpAndSettle();
  });

  testWidgets('given the effects off '
      'when a note is played '
      'then nothing is kept to draw', (tester) async {
    await pump(tester);
    controller
      ..setEnabled(false)
      ..noteOn(60, strength: 1);
    expect(store.effects, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('given a note held '
      'when others are struck, more than can show at once '
      'then each draws with a shader of its own, freed once it is over', (
    tester,
  ) async {
    await pump(tester);

    for (var note = 0; note < NoteEffectsStore.most + 4; note++) {
      controller.noteOn(40 + note, strength: 1);
    }

    final shaders = [for (final effect in store.effects) effect.shader];

    expect(store.effects, hasLength(NoteEffectsStore.most));
    expect(shaders, everyElement(isNotNull));
    expect(shaders.toSet(), hasLength(NoteEffectsStore.most));

    controller.setEnabled(false);
    expect(store.takeShader(NoteEffectEnum.glow), isNotNull);
    await tester.pumpAndSettle();
  });
}
