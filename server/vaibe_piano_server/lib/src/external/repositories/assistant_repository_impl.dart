import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';
import '../../domain/repositories/assistant_repository.dart';
import '../../domain/repositories/usage_repository.dart';
import '../datasources/claude_datasource.dart';
import '../models/claude_reply_model.dart';
import '../models/fingering_prompt_model.dart';
import '../models/variation_prompt_model.dart';

class AssistantRepositoryImpl implements AssistantRepository {
  const AssistantRepositoryImpl(
    this.claude,
    this.usageRepository, {
    required this.fingeringMaxTokens,
    required this.variationMaxTokens,
  });

  final ClaudeDatasource claude;
  final UsageRepository usageRepository;
  final int fingeringMaxTokens;
  final int variationMaxTokens;

  @override
  Future<FingeringAnswerEntity> fingering(
    String accountId,
    FingeringAskEntity ask,
  ) async {
    final prompt = FingeringPromptModel(ask);

    if (prompt.isTooLong) {
      throw const OnlineFailure(OnlineErrorReasonEnum.invalidRequest);
    }

    final claudeAsk = prompt.claudeAsk(maxTokens: fingeringMaxTokens);
    final reservedTokens = claudeAsk.mostTokens;
    final ClaudeReplyModel reply;

    await usageRepository.reserve(accountId, reservedTokens);

    try {
      reply = await claude.ask(claudeAsk);
    } on Object {
      await usageRepository.settle(
        accountId,
        reservedTokens: reservedTokens,
        inputTokens: 0,
        outputTokens: 0,
      );
      rethrow;
    }

    final usage = await usageRepository.settle(
      accountId,
      reservedTokens: reservedTokens,
      inputTokens: reply.inputTokens,
      outputTokens: reply.outputTokens,
    );

    reply.checkAnswered();

    return FingeringAnswerEntity(answer: reply.text.trim(), usage: usage);
  }

  @override
  Future<VariationAnswerEntity> variation(
    String accountId,
    VariationAskEntity ask,
  ) async {
    final prompt = VariationPromptModel(ask);

    if (prompt.isValid == false) {
      throw const OnlineFailure(OnlineErrorReasonEnum.invalidRequest);
    }

    final claudeAsk = prompt.claudeAsk(maxTokens: variationMaxTokens);
    final reservedTokens = claudeAsk.mostTokens;
    final ClaudeReplyModel reply;

    await usageRepository.reserve(accountId, reservedTokens);

    try {
      reply = await claude.ask(claudeAsk);
    } on Object {
      await usageRepository.settle(
        accountId,
        reservedTokens: reservedTokens,
        inputTokens: 0,
        outputTokens: 0,
      );
      rethrow;
    }

    final usage = await usageRepository.settle(
      accountId,
      reservedTokens: reservedTokens,
      inputTokens: reply.inputTokens,
      outputTokens: reply.outputTokens,
    );

    reply.checkAnswered();

    final notes = VariationPromptModel.notesOf(reply.text);

    if (notes.isEmpty) {
      throw const OnlineFailure(
        OnlineErrorReasonEnum.unexpected,
        'The variation had no note on the piano',
      );
    }

    return VariationAnswerEntity(notes: notes, usage: usage);
  }
}
