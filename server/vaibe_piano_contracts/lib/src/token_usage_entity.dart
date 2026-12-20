class TokenUsageEntity {
  const TokenUsageEntity({
    required this.month,
    required this.inputTokens,
    required this.outputTokens,
    required this.limit,
  });

  factory TokenUsageEntity.fromJson(Map<String, dynamic> json) =>
      TokenUsageEntity(
        month: json['month'] as String,
        inputTokens: json['input_tokens'] as int,
        outputTokens: json['output_tokens'] as int,
        limit: json['limit'] as int,
      );

  final String month;
  final int inputTokens;
  final int outputTokens;
  final int limit;

  int get usedTokens => inputTokens + outputTokens;

  int get remainingTokens => limit - usedTokens;

  Map<String, dynamic> toJson() => {
    'month': month,
    'input_tokens': inputTokens,
    'output_tokens': outputTokens,
    'limit': limit,
  };
}
