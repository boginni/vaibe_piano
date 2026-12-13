import 'dart:async';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_reserved_controller_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/repositories/midi_shortcut_repository.dart';
import 'midi_shortcuts_store.dart';

class MidiShortcutsController {
  const MidiShortcutsController(
    this.repository, {
    required this.store,
    this.echoTime = const Duration(milliseconds: 150),
  });

  final MidiShortcutRepository repository;
  final MidiShortcutsStore store;

  // How long after a sound button's program the others are its echoes.
  final Duration echoTime;

  Future<void> init() async {
    final result = await repository.load();
    if (result.isFailure) {
      result.failure.throwError();
    }
    store.state = MidiShortcutsStoreState(shortcuts: result.success);
  }

  // Asked again, it stops waiting.
  void learn(MidiShortcutSlot slot) => store.state = MidiShortcutsStoreState(
    shortcuts: store.state.shortcuts,
    learning: store.state.learning == slot ? null : slot,
  );

  void stopLearning() {
    if (store.state.learning case final learning?) {
      learn(learning);
    }
  }

  Future<void> clear(MidiShortcutSlot slot) =>
      _change(store.state.shortcuts.setting(slot, null));

  // With the sound heard now, waiting for its key.
  Future<void> addSound({SoundEntity? sound, String? preset}) async {
    final shortcuts = store.state.shortcuts;
    final id = shortcuts.sounds.fold(0, (id, s) => s.id >= id ? s.id + 1 : id);
    await _change(
      shortcuts.adding(
        SoundShortcutEntity(
          id: id,
          soundId: sound?.id,
          soundName: sound?.name,
          preset: preset,
        ),
      ),
      learning: (action: null, sound: id),
    );
  }

  Future<void> changeSound(SoundShortcutEntity sound) =>
      _change(store.state.shortcuts.replacing(sound));

  Future<void> removeSound(int id) =>
      _change(store.state.shortcuts.without(id));

  // Whether the event is a hot key's, and so is not to be played.
  bool handle(MidiEvent event, void Function(MidiShortcutSlot) onShortcut) {
    final (trigger, pressed) = switch (event) {
      NoteOn(:final note) => (MidiTriggerEntity.note(note), true),
      NoteOff(:final note) => (MidiTriggerEntity.note(note), false),
      ControllerChange(:final number, :final value) => _controller(
        number,
        value,
      ),
      ProgramChange(:final program) => (
        MidiTriggerEntity.program(program, bank: _bankPicked),
        true,
      ),
      SustainPedal() || ControlChange() || PitchBend() => (null, false),
    };
    if (trigger == null) {
      return false;
    }
    final state = store.state;
    if (state.learning case final learning? when pressed) {
      if (event is ProgramChange) {
        _programmed(trigger);
      }
      unawaited(_change(state.shortcuts.setting(learning, trigger)));
      return true;
    }
    final slot = state.byTrigger[trigger];
    if (slot != null && pressed) {
      if (event is ProgramChange && _isEcho(trigger)) {
        return true;
      }
      onShortcut(slot);
    }
    return slot != null;
  }

  // A piano may send a program for each of its parts when one sound button is
  // pressed. The first is the button's, the one learnt; another hot key's
  // right after it would take its sound away while it loads.
  bool _isEcho(MidiTriggerEntity trigger) {
    final since = store.sinceProgram;
    if (since.isRunning &&
        since.elapsed < echoTime &&
        trigger != store.program) {
      return true;
    }
    _programmed(trigger);
    return false;
  }

  void _programmed(MidiTriggerEntity trigger) {
    store
      ..program = trigger
      ..sinceProgram.reset()
      ..sinceProgram.start();
  }

  // Some buttons send 127 then 0, others the same value at each press.
  (MidiTriggerEntity?, bool) _controller(int number, int value) {
    final before = store.controllers[number];
    store.controllers[number] = value;
    if (MidiReservedControllerEnum.isReserved(number)) {
      return (null, false);
    }
    final pressed =
        value >= 64 && (before == null || before < 64 || before == value);
    return (MidiTriggerEntity.controller(number), pressed);
  }

  int get _bankPicked =>
      (store.controllers[MidiReservedControllerEnum.bank.number] ?? 0) << 7 |
      (store.controllers[MidiReservedControllerEnum.bankFine.number] ?? 0);

  Future<void> _change(
    MidiShortcutsEntity shortcuts, {
    MidiShortcutSlot? learning,
  }) async {
    store.state = MidiShortcutsStoreState(
      shortcuts: shortcuts,
      learning: learning,
    );
    final result = await repository.save(shortcuts);
    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
