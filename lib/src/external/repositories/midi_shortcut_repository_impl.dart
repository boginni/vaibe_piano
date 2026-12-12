import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/midi_shortcuts/midi_shortcuts_entity.dart';
import '../../domain/failures/midi_shortcut_failure.dart';
import '../../domain/repositories/midi_shortcut_repository.dart';
import '../datasources/midi_shortcuts_datasource.dart';
import '../dto/models/midi_shortcuts_model.dart';

class MidiShortcutRepositoryImpl implements MidiShortcutRepository {
  const MidiShortcutRepositoryImpl(this.datasource);

  final MidiShortcutsDatasource datasource;

  @override
  Future<Result<MidiShortcutsEntity>> load() async {
    try {
      return Result.success(
        MidiShortcutsModel.fromJson(await datasource.read()),
      );
    } catch (e, s) {
      return Result.failure(MidiShortcutFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(MidiShortcutsEntity shortcuts) async {
    try {
      await datasource.write(MidiShortcutsModel.toJson(shortcuts));
      return const Result.success();
    } catch (e, s) {
      return Result.failure(MidiShortcutFailure(e, s));
    }
  }
}
