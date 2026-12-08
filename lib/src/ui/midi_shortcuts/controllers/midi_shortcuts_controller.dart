import 'dart:async';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/midi_shortcut_enum.dart';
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

  // The next key pressed on the MIDI keyboard becomes the shortcut's; asked
  // again, it stops waiting.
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

  // On the MIDI hot path, before the sound: whether the event is a
  // shortcut's key (or the key being learnt), so it doesn't sound. onShortcut
  // gets the shortcut a key press fires.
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
          // Saving is off the hot path; a failure surfaces on its own.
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
