import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

abstract interface class AssistantRepository {
  Future<FingeringAnswerEntity> fingering(
    String accountId,
    FingeringAskEntity ask,
  );

  Future<VariationAnswerEntity> variation(
    String accountId,
    VariationAskEntity ask,
  );
}
