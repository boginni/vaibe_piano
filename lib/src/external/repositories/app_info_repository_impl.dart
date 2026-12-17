import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/about/app_info_entity.dart';
import '../../domain/failures/app_info_failure.dart';
import '../../domain/repositories/app_info_repository.dart';
import '../datasources/app_info_datasource.dart';

class AppInfoRepositoryImpl implements AppInfoRepository {
  const AppInfoRepositoryImpl(this.datasource);

  final AppInfoDatasource datasource;

  @override
  Future<Result<AppInfoEntity>> read() async {
    try {
      final packageInfo = await datasource.read();

      return Result.success(
        AppInfoEntity(
          version: packageInfo.version,
          build: packageInfo.buildNumber,
        ),
      );
    } catch (e, s) {
      return Result.failure(AppInfoFailure(e, s));
    }
  }
}
