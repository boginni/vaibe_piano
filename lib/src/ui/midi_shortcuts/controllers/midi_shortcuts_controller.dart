import 'dart:async';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/repositories/midi_shortcut_repository.dart';
import 'midi_shortcuts_store.dart';

class MidiShortcutsController {
  const MidiShortcutsController(this.repository, {required this.store});

  final MidiShortcutRepository repository;
  final MidiShortcutsStore store;

  Future<void> init() async {
    final result = await repository.load();
    if (result.isFailure) {
      result.failure.throwError();
    }
    store.state = store.state.copyWith(keys: result.success);
  }

  void learn(MidiShortcutEnum shortcut) => store.state = store.state.copyWith(
    learning: () => store.state.learning == shortcut ? null : shortcut,
  );

  Future<void> clear(MidiShortcutEnum shortcut) async {
    store.state = store.state.copyWith(
      keys: {...store.state.keys}..remove(shortcut),
      learning: () => null,
    );
    await _save();
  }

  bool handle(MidiEvent event, void Function(MidiShortcutEnum) onShortcut) {
    final state = store.state;
    switch (event) {
      case NoteOn(:final note):
        if (state.learning case final learning?) {
          store.state = state.copyWith(
            keys: {
              for (final MapEntry(:key, :value) in state.keys.entries)
                if (value != note) key: value,
              learning: note,
            },
            learning: () => null,
          );
          unawaited(_save());
          return true;
        }
        if (state.byNote[note] case final shortcut?) {
          onShortcut(shortcut);
          return true;
        }
        return false;
      case NoteOff(:final note):
        return state.byNote.containsKey(note);
      default:
        return false;
    }
  }

  Future<void> _save() async {
    final result = await repository.save(store.state.keys);
    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
