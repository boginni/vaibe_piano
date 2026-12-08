import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_controller.dart';
import 'package:vaibe_piano/src/ui/midi_shortcuts/controllers/midi_shortcuts_store.dart';

import '../../../fakes/fake_repositories.dart';

void main() {
  late FakeMidiShortcutRepository repository;
  late MidiShortcutsStore store;
  late MidiShortcutsController controller;
  late List<MidiShortcutEnum> fired;

  setUp(() {
    repository = FakeMidiShortcutRepository();
    store = MidiShortcutsStore();
    controller = MidiShortcutsController(repository, store: store);
    fired = [];
  });

  bool handle(MidiEvent event) => controller.handle(event, fired.add);

  test(
    'given a saved key '
    'when the shortcuts load '
    'then its press fires the shortcut instead of sounding',
    () async {
      repository.loaded = const Result.success({
        MidiShortcutEnum.startOver: 21,
      });
      await controller.init();

      expect(handle(const NoteOn(21, 1)), isTrue);
      expect(handle(const NoteOff(21)), isTrue);
      expect(handle(const NoteOn(60, 1)), isFalse);
      expect(handle(const SustainPedal(pressed: true)), isFalse);
      expect(fired, [MidiShortcutEnum.startOver]);
    },
  );

  test(
    'given a shortcut learning '
    'when a key is pressed '
    'then the shortcut gets it, saves it, and fires nothing yet',
    () {
      controller.learn(MidiShortcutEnum.startOver);

      expect(handle(const NoteOn(108, 1)), isTrue);

      expect(store.state.keys, {MidiShortcutEnum.startOver: 108});
      expect(store.state.learning, isNull);
      expect(repository.saved.single, {MidiShortcutEnum.startOver: 108});
      expect(fired, isEmpty);
    },
  );

  test(
    'given a shortcut learning '
    'when it is asked to learn again '
    'then it stops waiting and keys sound as before',
    () {
      controller
        ..learn(MidiShortcutEnum.startOver)
        ..learn(MidiShortcutEnum.startOver);

      expect(handle(const NoteOn(60, 1)), isFalse);
      expect(store.state.keys, isEmpty);
    },
  );

  test(
    'given a shortcut key '
    'when it is cleared '
    'then the key sounds again and that is saved',
    () async {
      repository.loaded = const Result.success({
        MidiShortcutEnum.startOver: 21,
      });
      await controller.init();

      await controller.clear(MidiShortcutEnum.startOver);

      expect(handle(const NoteOn(21, 1)), isFalse);
      expect(repository.saved.single, isEmpty);
    },
  );
}
