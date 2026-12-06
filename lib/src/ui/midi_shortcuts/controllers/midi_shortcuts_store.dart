import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_shortcut.dart';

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
  final Map<MidiShortcut, int> keys;

  // The shortcut the next key pressed is given to.
  final MidiShortcut? learning;

  // The same, looked up by note on the hot path: built on the first look,
  // not on every change.
  late final Map<int, MidiShortcut> byNote = {
    for (final MapEntry(:key, :value) in keys.entries) value: key,
  };

  MidiShortcutsStoreState copyWith({
    Map<MidiShortcut, int>? keys,
    MidiShortcut? Function()? learning,
  }) => MidiShortcutsStoreState(
    keys: keys ?? this.keys,
    learning: learning == null ? this.learning : learning(),
  );
}
