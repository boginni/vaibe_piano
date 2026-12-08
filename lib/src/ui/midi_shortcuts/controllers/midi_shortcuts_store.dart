import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_shortcut_enum.dart';

class MidiShortcutsStore extends ChangeNotifier
    implements ValueListenable<MidiShortcutsStoreState> {
  MidiShortcutsStoreState _state = MidiShortcutsStoreState();

  MidiShortcutsStoreState get state => _state;

  set state(MidiShortcutsStoreState value) {
    _state = value;
    notifyListeners();
  }

  @override
  MidiShortcutsStoreState get value => _state;
}

final class MidiShortcutsStoreState {
  MidiShortcutsStoreState({this.keys = const {}, this.learning});

  // Each shortcut's MIDI note.
  final Map<MidiShortcutEnum, int> keys;

  // The shortcut the next key pressed is given to.
  final MidiShortcutEnum? learning;

  // The same, looked up by note on the hot path: built on the first look,
  // not on every change.
  late final Map<int, MidiShortcutEnum> byNote = {
    for (final MapEntry(:key, :value) in keys.entries) value: key,
  };

  MidiShortcutsStoreState copyWith({
    Map<MidiShortcutEnum, int>? keys,
    MidiShortcutEnum? Function()? learning,
  }) => MidiShortcutsStoreState(
    keys: keys ?? this.keys,
    learning: learning == null ? this.learning : learning(),
  );
}
