import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/midi_shortcuts/midi_shortcut_enum.dart';

abstract interface class MidiShortcutRepository {
  Future<Result<Map<MidiShortcutEnum, int>>> load();

  Future<Result<void>> save(Map<MidiShortcutEnum, int> shortcuts);
}
