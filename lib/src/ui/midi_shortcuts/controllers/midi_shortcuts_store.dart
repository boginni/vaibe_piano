import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';

class MidiShortcutsStore extends ChangeNotifier
    implements ValueListenable<MidiShortcutsStoreState> {
  MidiShortcutsStoreState _state = MidiShortcutsStoreState.initial();

  /// What the keyboard said last, to tell a press from a release and a sound
  /// button's bank. Read on the notes' path, so nothing listens.
  /// The last value of each controller, by channel and number
  /// (`channel << 7 | number`): a keyboard's parts each pick their own bank.
  final Map<int, int> controllers = {};

  /// The program that last picked a hot key, and how long ago.
  MidiTriggerEntity? program;
  final Stopwatch sinceProgram = Stopwatch();

  MidiShortcutsStoreState get state => _state;

  set state(MidiShortcutsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  MidiShortcutsStoreState get value => _state;
}

final class MidiShortcutsStoreState {
  MidiShortcutsStoreState({
    this.shortcuts = const MidiShortcutsEntity(),
    this.learning,
  });

  MidiShortcutsStoreState.initial() : this();

  final MidiShortcutsEntity shortcuts;

  final MidiShortcutSlotEntity? learning;

  late final Map<MidiTriggerEntity, MidiShortcutSlotEntity> byTrigger = {
    for (final MapEntry(:key, :value) in shortcuts.actions.entries)
      value: ActionSlotEntity(key),
    for (final sound in shortcuts.sounds)
      ?sound.trigger: SoundSlotEntity(sound.id),
  };
}
