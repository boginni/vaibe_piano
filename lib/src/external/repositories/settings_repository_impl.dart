import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../domain/dto/entities/settings/settings_entity.dart';
import '../../domain/failures/settings_failure.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this.datasource);

  final SettingsDatasource datasource;

  @override
  Future<Result<SettingsEntity>> load() async {
    try {
      final saved = await datasource.read();
      const defaults = SettingsEntity();
      return Result.success(
        SettingsEntity(
          naming:
              NoteNamingEnum.values.asNameMap()[saved['naming']] ??
              defaults.naming,
          microphone: saved['microphone'] as bool? ?? defaults.microphone,
        ),
      );
    } catch (e, s) {
      return Result.failure(SettingsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(SettingsEntity settings) async {
    try {
      await datasource.write({
        'naming': settings.naming.name,
        'microphone': settings.microphone,
      });
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SettingsFailure(e, s));
    }
  }
}
