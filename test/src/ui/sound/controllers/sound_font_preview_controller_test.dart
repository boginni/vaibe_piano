import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_family_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_font_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/synth_channel_entity.dart';
import 'package:vaibe_piano/src/domain/failures/sound_font_failure.dart';
import 'package:vaibe_piano/src/domain/failures/sound_load_failure.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_controller.dart';
import 'package:vaibe_piano/src/ui/sound/controllers/sound_font_preview_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  const preview = SynthChannelEntity.preview;
  const fluid = SoundFontEntity('/downloads/fluid_r3_gm.sf2');
  const jeux = SoundFontEntity('/downloads/jeux14.sf2');
  const organ = SoundEntity(
    id: 'sf2:0',
    name: 'Organ',
    family: SoundFamilyEnum.organ,
  );

  late FakeSoundFontPreviewRepository repository;
  late FakeSynthRepository synth;
  late SoundFontPreviewStore store;
  late SoundFontPreviewController controller;

  setUp(() {
    repository = FakeSoundFontPreviewRepository()
      ..sounds = const Result.success([organ]);
    synth = FakeSynthRepository();
    store = SoundFontPreviewStore();
    controller = SoundFontPreviewController(
      repository,
      synth,
      store: store,
      chord: const [60, 64],
    );
  });

  test(
    'given no preview '
    'when a SoundFont is opened '
    'then its sounds and size are shown, and its dialog is put up once',
    () async {
      expect(controller.takeDialog(), isFalse);

      await controller.open(fluid);

      final state = store.state as SoundFontPreviewStoreSuccessState;

      expect(state.preview.sounds, [organ]);
      expect(state.preview.sizeInBytes, 3 * 1024 * 1024);
      expect(store.soundFont, fluid);
      expect(controller.takeDialog(), isTrue);
      expect(controller.takeDialog(), isFalse);
    },
  );

  test('given a SoundFont that cannot be read '
      'when it is opened '
      'then the failure is shown in the preview', () async {
    repository.sounds = const Result.failure(
      SoundFontFailure('bad file', StackTrace.empty),
    );

    await expectLater(
      controller.open(fluid),
      throwsA(isA<SoundFontFailure>()),
    );

    expect(store.state, isA<SoundFontPreviewStoreFailureState>());
    expect(store.soundFont, fluid);
  });

  test('given a preview shown '
      'when another SoundFont is given to the app '
      'then it shows in the same dialog', () async {
    await controller.open(fluid);
    controller.takeDialog();

    await controller.open(jeux);

    expect(store.soundFont, jeux);
    expect(controller.takeDialog(), isFalse);
  });

  test('given a preview '
      'when a sound is held, then let go '
      'then its chord sounds on the preview channel, then stops', () async {
    await controller.open(fluid);

    await controller.startHearing(organ);

    expect(repository.preparedSounds, [organ]);
    expect(store.hearing, organ);
    expect(synth.performedBy(preview), [
      isA<NoteOnEvent>().having((e) => e.note, 'note', 60),
      isA<NoteOnEvent>().having((e) => e.note, 'note', 64),
    ]);

    controller.stopHearing();

    expect(store.hearing, isNull);
    expect(synth.released, [preview]);
  });

  test('given a sound slow to get ready '
      'when it is let go before it is '
      'then it never sounds', () async {
    await controller.open(fluid);
    repository.preparing = Completer();

    final hearing = controller.startHearing(organ);

    controller.stopHearing();
    repository.preparing!.complete();
    await hearing;

    expect(synth.performedBy(preview), isEmpty);
  });

  test(
    'given a sound that cannot be rendered '
    'when it is held '
    'then nothing sounds and the failure is shown under the sounds',
    () async {
      await controller.open(fluid);
      repository.prepared = const Result.failure(
        SoundLoadFailure(organ, 'no samples', StackTrace.empty),
      );

      await expectLater(
        controller.startHearing(organ),
        throwsA(isA<SoundLoadFailure>()),
      );

      expect(synth.performedBy(preview), isEmpty);
      expect(store.hearing, isNull);
      expect(
        (store.state as SoundFontPreviewStoreSuccessState).failure,
        isA<SoundLoadFailure>(),
      );
    },
  );

  test('given a preview shown '
      'when it is closed '
      'then nothing is shown and the SoundFont is let go of', () async {
    await controller.open(fluid);
    controller.takeDialog();

    await controller.close();

    expect(store.state, isA<SoundFontPreviewStoreInitialState>());
    expect(store.shown, isFalse);
    expect(repository.closes, 1);
  });
}
