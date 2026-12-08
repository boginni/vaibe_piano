import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';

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

  final Map<MidiShortcutEnum, int> keys;

  final MidiShortcutEnum? learning;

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
