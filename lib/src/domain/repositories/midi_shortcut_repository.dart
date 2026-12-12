import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';

abstract interface class MidiShortcutRepository {
  Future<Result<MidiShortcutsEntity>> load();

  Future<Result<void>> save(MidiShortcutsEntity shortcuts);
}
