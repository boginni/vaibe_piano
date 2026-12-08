import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/settings/settings_entity.dart';

abstract interface class SettingsRepository {
  Future<Result<SettingsEntity>> load();

  Future<Result<void>> save(SettingsEntity settings);
}
