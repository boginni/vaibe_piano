import 'dart:async';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_reserved_controller_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/repositories/midi_shortcut_repository.dart';
import 'midi_shortcuts_store.dart';
import 'records/trigger_press_record.dart';

class MidiShortcutsController {
  const MidiShortcutsController(
    this.repository, {
    required this.store,
    this.echoTime = const Duration(milliseconds: 150),
  });

  final MidiShortcutRepository repository;
  final MidiShortcutsStore store;

  final Duration echoTime;

  Future<void> init() async {
    final result = await repository.load();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.state = MidiShortcutsStoreState(shortcuts: result.success);
  }

  void learn(MidiShortcutSlotEntity slot) =>
      store.state = MidiShortcutsStoreState(
        shortcuts: store.state.shortcuts,
        learning: store.state.learning == slot ? null : slot,
      );

  void stopLearning() {
    if (store.state.learning case final learningSlot?) {
      learn(learningSlot);
    }
  }

  Future<void> clear(MidiShortcutSlotEntity slot) =>
      _changeShortcuts(store.state.shortcuts.clearing(slot));

  Future<void> addSound({SoundEntity? sound, String? preset}) async {
    final shortcuts = store.state.shortcuts;
    final id = shortcuts.sounds.fold(0, (id, s) => s.id >= id ? s.id + 1 : id);

    await _changeShortcuts(
      shortcuts.adding(
        SoundShortcutEntity(
          id: id,
          soundId: sound?.id,
          soundName: sound?.name,
          preset: preset,
        ),
      ),
      learningSlot: SoundSlotEntity(id),
    );
  }

  Future<void> changeSound(SoundShortcutEntity sound) =>
      _changeShortcuts(store.state.shortcuts.replacing(sound));

  Future<void> removeSound(int id) =>
      _changeShortcuts(store.state.shortcuts.without(id));

  bool handle(
    MidiEvent event,
    void Function(MidiShortcutSlotEntity) onShortcut,
  ) {
    final press = switch (event) {
      NoteOnEvent(:final note) => TriggerPressRecord(
        trigger: MidiTriggerEntity.note(note),
        isPressed: true,
      ),
      NoteOffEvent(:final note) => TriggerPressRecord(
        trigger: MidiTriggerEntity.note(note),
        isPressed: false,
      ),
      ControllerChangeEvent(
        :final number,
        value: final controllerValue,
        :final channel,
      ) =>
        _controllerPress(number, controllerValue, channel),
      ProgramChangeEvent(:final program, :final channel) => TriggerPressRecord(
        trigger: MidiTriggerEntity.program(program, bank: _bankOn(channel)),
        isPressed: true,
      ),
      SustainPedalEvent() || ControlChangeEvent() || PitchBendEvent() => null,
    };

    if (press == null) {
      return false;
    }

    final trigger = press.trigger;

    final state = store.state;

    if (state.learning case final learningSlot? when press.isPressed) {
      if (event is ProgramChangeEvent) {
        _rememberProgram(trigger);
      }

      unawaited(
        _changeShortcuts(
          state.shortcuts.movingTrigger(trigger, targetSlot: learningSlot),
        ),
      );
      return true;
    }

    final slot = state.byTrigger[trigger];

    if (slot != null && press.isPressed) {
      final isProgramEcho = event is ProgramChangeEvent && _isEcho(trigger);

      if (isProgramEcho) {
        return true;
      }

      onShortcut(slot);
    }

    return slot != null;
  }

  /// QUIRK: a piano's sound button may send a program per part.
  ///
  /// QUIRK: the first is the button's; a later hot key's would take its sound away.
  bool _isEcho(MidiTriggerEntity trigger) {
    final since = store.sinceProgram;

    final isWithinEchoTime = since.isRunning && since.elapsed < echoTime;

    if (isWithinEchoTime && trigger != store.program) {
      return true;
    }

    _rememberProgram(trigger);

    return false;
  }

  void _rememberProgram(MidiTriggerEntity trigger) {
    store
      ..program = trigger
      ..sinceProgram.reset()
      ..sinceProgram.start();
  }

  /// QUIRK: some buttons send 127 then 0, others one value each press.
  TriggerPressRecord? _controllerPress(
    int number,
    int controllerValue,
    int channel,
  ) {
    final controllerId = channel << 7 | number;
    final previousValue = store.controllers[controllerId];

    store.controllers[controllerId] = controllerValue;

    if (MidiReservedControllerEnum.isReserved(number)) {
      return null;
    }

    final isPressed =
        controllerValue >= 64 &&
        (previousValue == null ||
            previousValue < 64 ||
            previousValue == controllerValue);

    return TriggerPressRecord(
      trigger: MidiTriggerEntity.controller(number),
      isPressed: isPressed,
    );
  }

  int _bankOn(int channel) =>
      (store.controllers[channel << 7 |
                  MidiReservedControllerEnum.bank.number] ??
              0) <<
          7 |
      (store.controllers[channel << 7 |
              MidiReservedControllerEnum.bankFine.number] ??
          0);

  Future<void> _changeShortcuts(
    MidiShortcutsEntity shortcuts, {
    MidiShortcutSlotEntity? learningSlot,
  }) async {
    store.state = MidiShortcutsStoreState(
      shortcuts: shortcuts,
      learning: learningSlot,
    );
    final result = await repository.save(shortcuts);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
