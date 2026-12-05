import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/midi_shortcut.dart';

abstract interface class MidiShortcutRepository {
  // Each shortcut with the MIDI note of its key, as saved.
  Future<Result<Map<MidiShortcut, int>>> load();

  Future<Result<void>> save(Map<MidiShortcut, int> shortcuts);
}
