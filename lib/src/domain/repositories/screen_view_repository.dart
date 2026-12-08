import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/shell/screen_view_entity.dart';

abstract interface class ScreenViewRepository {
  Future<Result<ScreenViewEntity>> load();

  Future<Result<void>> save(ScreenViewEntity view);
}
