import '../models/usage_count_model.dart';
import '../stores/memory_usage_store.dart';
import 'usage_datasource.dart';

class MemoryUsageDatasource implements UsageDatasource {
  const MemoryUsageDatasource(this.store);

  final MemoryUsageStore store;

  Map<String, UsageCountModel> get counters => store.counters;

  @override
  Future<UsageCountModel> read(String counterId) async =>
      counters[counterId] ?? UsageCountModel.none;

  @override
  Future<bool> replaceIfUnchanged(
    String counterId,
    UsageCountModel counts,
  ) async {
    counters[counterId] = counts;

    return true;
  }

  @override
  Future<void> add(
    String counterId, {
    required int inputTokens,
    required int outputTokens,
    required int reservedTokens,
  }) async {
    final counts = counters[counterId] ?? UsageCountModel.none;

    counters[counterId] = UsageCountModel(
      inputTokens: counts.inputTokens + inputTokens,
      outputTokens: counts.outputTokens + outputTokens,
      reservedTokens: counts.reservedTokens + reservedTokens,
    );
  }
}
