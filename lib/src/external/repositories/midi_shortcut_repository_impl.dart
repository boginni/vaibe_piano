import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../domain/failures/midi_shortcut_failure.dart';
import '../../domain/repositories/midi_shortcut_repository.dart';
import '../datasources/midi_shortcuts_datasource.dart';

class MidiShortcutRepositoryImpl implements MidiShortcutRepository {
  const MidiShortcutRepositoryImpl(this.datasource);

  final MidiShortcutsDatasource datasource;

  @override
  Future<Result<Map<MidiShortcutEnum, int>>> load() async {
    try {
      final saved = await datasource.read();
      return Result.success({
        for (final shortcut in MidiShortcutEnum.values)
          if (saved[shortcut.name] case final int note) shortcut: note,
      });
    } catch (e, s) {
      return Result.failure(MidiShortcutFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(Map<MidiShortcutEnum, int> shortcuts) async {
    try {
      await datasource.write({
        for (final MapEntry(:key, :value) in shortcuts.entries) key.name: value,
      });
      return const Result.success();
    } catch (e, s) {
      return Result.failure(MidiShortcutFailure(e, s));
    }
  }
}
