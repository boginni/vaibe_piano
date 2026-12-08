import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/midi_shortcut_enum.dart';

abstract interface class MidiShortcutRepository {
  // Each shortcut with the MIDI note of its key, as saved.
  Future<Result<Map<MidiShortcutEnum, int>>> load();

  Future<Result<void>> save(Map<MidiShortcutEnum, int> shortcuts);
}
