import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';
import '../../domain/repositories/usage_repository.dart';
import '../datasources/usage_datasource.dart';
import '../models/usage_count_model.dart';

class UsageRepositoryImpl implements UsageRepository {
  const UsageRepositoryImpl(
    this.datasource, {
    required this.monthlyLimit,
    required this.now,
  });

  static const reserveAttempts = 5;

  final UsageDatasource datasource;
  final int monthlyLimit;
  final DateTime Function() now;

  String get month {
    final today = now().toUtc();
    final monthNumber = '${today.month}'.padLeft(2, '0');

    return '${today.year}-$monthNumber';
  }

  @override
  Future<TokenUsageEntity> usage(String accountId) async {
    final counts = await datasource.read('${accountId}_$month');

    return TokenUsageEntity(
      month: month,
      inputTokens: counts.inputTokens,
      outputTokens: counts.outputTokens,
      limit: monthlyLimit,
    );
  }

  @override
  Future<void> reserve(String accountId, int tokens) async {
    final counterId = '${accountId}_$month';

    for (var attempt = 0; attempt < reserveAttempts; attempt++) {
      final UsageCountModel counts = await datasource.read(counterId);
      final isOverLimit = counts.spentOrHeldTokens + tokens > monthlyLimit;

      if (isOverLimit) {
        throw const OnlineFailure(OnlineErrorReasonEnum.quotaExceeded);
      }

      final isReserved = await datasource.replaceIfUnchanged(
        counterId,
        counts.reserving(tokens),
      );

      if (isReserved) {
        return;
      }
    }

    throw const OnlineFailure(
      OnlineErrorReasonEnum.unexpected,
      'The usage kept changing while it was reserved',
    );
  }

  @override
  Future<TokenUsageEntity> settle(
    String accountId, {
    required int reservedTokens,
    required int inputTokens,
    required int outputTokens,
  }) async {
    await datasource.add(
      '${accountId}_$month',
      inputTokens: inputTokens,
      outputTokens: outputTokens,
      reservedTokens: -reservedTokens,
    );

    return usage(accountId);
  }
}
