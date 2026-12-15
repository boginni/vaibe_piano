import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_entity.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  const startOver = ActionSlotEntity(MidiShortcutEnum.startOver);
  const pause = ActionSlotEntity(MidiShortcutEnum.pause);
  late FakeMidiShortcutRepository repository;
  late MidiShortcutsStore store;
  late MidiShortcutsController controller;
  late List<MidiShortcutSlotEntity> fired;

  setUp(() {
    repository = FakeMidiShortcutRepository();
    store = MidiShortcutsStore();
    controller = MidiShortcutsController(repository, store: store);
    fired = [];
  });

  bool handle(MidiEvent event) => controller.handle(event, fired.add);
  Map<MidiShortcutEnum, MidiTriggerEntity> actions() =>
      store.state.shortcuts.actions;

  test('given a saved key '
      'when the shortcuts load '
      'then its press fires the shortcut instead of sounding', () async {
    repository.loaded = const Result.success(
      MidiShortcutsEntity(
        actions: {MidiShortcutEnum.startOver: MidiTriggerEntity.note(21)},
      ),
    );
    await controller.init();

    expect(handle(const NoteOnEvent(21, 1)), isTrue);
    expect(handle(const NoteOffEvent(21)), isTrue);
    expect(handle(const NoteOnEvent(60, 1)), isFalse);
    expect(handle(const SustainPedalEvent(pressed: true)), isFalse);
    expect(fired, [startOver]);
  });

  test('given a shortcut learning '
      'when a key is pressed '
      'then the shortcut gets it, saves it, and fires nothing yet', () {
    controller.learn(startOver);

    expect(handle(const NoteOnEvent(108, 1)), isTrue);

    expect(actions(), {
      MidiShortcutEnum.startOver: const MidiTriggerEntity.note(108),
    });
    expect(store.state.learning, isNull);
    expect(repository.saved.single, store.state.shortcuts);
    expect(fired, isEmpty);
  });

  test('given a shortcut learning '
      'when it is asked to learn again '
      'then it stops waiting and keys sound as before', () {
    controller
      ..learn(startOver)
      ..learn(startOver);

    expect(handle(const NoteOnEvent(60, 1)), isFalse);
    expect(actions(), isEmpty);
  });

  test('given a shortcut key '
      'when it is cleared '
      'then the key sounds again and that is saved', () async {
    controller.learn(startOver);
    handle(const NoteOnEvent(21, 1));

    await controller.clear(startOver);

    expect(handle(const NoteOnEvent(21, 1)), isFalse);
    expect(repository.saved.last.actions, isEmpty);
  });

  test(
    'given the organ button, which sends its bank before its program '
    'when a sound learns it '
    'then only that button picks the sound, not its bank nor another',
    () async {
      await controller.addSound(sound: SoundEntity.synthPiano);
      expect(store.state.learning, const SoundSlotEntity(0));
      expect(handle(const ControllerChangeEvent(0, 1)), isFalse);
      expect(handle(const ControllerChangeEvent(32, 3)), isFalse);
      expect(handle(const ProgramChangeEvent(19)), isTrue);

      expect(
        store.state.shortcuts.sounds.single.trigger,
        const MidiTriggerEntity.program(19, bank: 131),
      );
      expect(handle(const ProgramChangeEvent(19)), isTrue);
      handle(const ControllerChangeEvent(32, 0));
      expect(handle(const ProgramChangeEvent(19)), isFalse);
      expect(fired, [const SoundSlotEntity(0)]);
    },
  );

  test(
    'given a sound button learnt with its bank on the first channel '
    'when a layer on another channel picks another bank before the program '
    'then the button still picks its sound',
    () async {
      await controller.addSound(sound: SoundEntity.synthPiano);
      handle(const ControllerChangeEvent(0, 64));
      handle(const ControllerChangeEvent(32, 0));
      handle(const ProgramChangeEvent(16));
      expect(
        store.state.shortcuts.sounds.single.trigger,
        const MidiTriggerEntity.program(16, bank: 8192),
      );

      handle(const ControllerChangeEvent(0, 64));
      handle(const ControllerChangeEvent(0, 0, channel: 1));
      handle(const ControllerChangeEvent(32, 5, channel: 1));
      handle(const ProgramChangeEvent(16));

      expect(fired, [const SoundSlotEntity(0)]);
    },
  );

  test(
    'given a piano and an organ button '
    'when a press of the organ sends the piano right after it '
    'then only the organ is picked, and the piano can be a moment later',
    () async {
      const organ = MidiTriggerEntity.program(30);
      const piano = MidiTriggerEntity.program(16);
      repository.loaded = const Result.success(
        MidiShortcutsEntity(
          sounds: [
            SoundShortcutEntity(id: 0, trigger: piano),
            SoundShortcutEntity(id: 1, trigger: organ),
          ],
        ),
      );
      await controller.init();

      expect(handle(const ProgramChangeEvent(30)), isTrue);
      expect(handle(const ProgramChangeEvent(16)), isTrue);
      expect(fired, [const SoundSlotEntity(1)]);

      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(handle(const ProgramChangeEvent(16)), isTrue);
      expect(fired.last, const SoundSlotEntity(0));
    },
  );

  test(
    'given a button that sends on and off '
    'when it is pressed and let go '
    'then it fires once, and once for each press of one that never lets go',
    () {
      controller.learn(pause);
      handle(const ControllerChangeEvent(67, 127));
      handle(const ControllerChangeEvent(67, 0));
      expect(fired, isEmpty);

      handle(const ControllerChangeEvent(67, 127));
      handle(const ControllerChangeEvent(67, 0));
      expect(fired, [pause]);

      handle(const ControllerChangeEvent(67, 127));
      handle(const ControllerChangeEvent(67, 127));
      expect(fired, [pause, pause, pause]);
    },
  );

  test('given a key that starts over '
      'when pausing learns the same one '
      'then it only pauses', () {
    controller.learn(startOver);
    handle(const NoteOnEvent(21, 1));
    controller.learn(pause);
    handle(const NoteOnEvent(21, 1));

    expect(actions().keys, [MidiShortcutEnum.pause]);
  });
}
