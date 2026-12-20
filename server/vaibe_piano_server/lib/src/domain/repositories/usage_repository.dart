import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

abstract interface class UsageRepository {
  Future<TokenUsageEntity> usage(String accountId);

  Future<void> reserve(String accountId, int tokens);

  Future<TokenUsageEntity> settle(
    String accountId, {
    required int reservedTokens,
    required int inputTokens,
    required int outputTokens,
  });
}
