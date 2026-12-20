import '../models/usage_count_model.dart';

abstract interface class UsageDatasource {
  Future<UsageCountModel> read(String counterId);

  Future<bool> replaceIfUnchanged(String counterId, UsageCountModel counts);

  Future<void> add(
    String counterId, {
    required int inputTokens,
    required int outputTokens,
    required int reservedTokens,
  });
}
