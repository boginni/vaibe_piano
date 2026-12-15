import 'package:error_handler_with_result/error_handler_with_result.dart';

abstract interface class BrowserRepository {
  Future<Result<void>> openWebsite(String url);
}
