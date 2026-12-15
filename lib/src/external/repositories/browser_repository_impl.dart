import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/failures/browser_failure.dart';
import '../../domain/repositories/browser_repository.dart';
import '../datasources/browser_datasource.dart';

class BrowserRepositoryImpl implements BrowserRepository {
  const BrowserRepositoryImpl(this.datasource);

  final BrowserDatasource datasource;

  @override
  Future<Result<void>> openWebsite(String url) async {
    try {
      await datasource.open(url);

      return const Result.success();
    } catch (e, s) {
      return Result.failure(BrowserFailure(e, s));
    }
  }
}
