import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/about/app_info_entity.dart';

abstract interface class AppInfoRepository {
  Future<Result<AppInfoEntity>> read();
}
