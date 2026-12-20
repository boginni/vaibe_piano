class ClaudeAskModel {
  const ClaudeAskModel({
    required this.system,
    required this.prompt,
    required this.maxTokens,
    required this.effort,
    this.answerSchema,
  });

  static const _charactersPerToken = 3;
  static const _overheadTokens = 200;

  final String system;
  final String prompt;
  final int maxTokens;
  final String effort;
  final Map<String, dynamic>? answerSchema;

  int get mostTokens =>
      (system.length + prompt.length) ~/ _charactersPerToken +
      _overheadTokens +
      maxTokens;

  Map<String, dynamic> bodyFor(String model) {
    final schema = answerSchema;

    return {
      'model': model,
      'max_tokens': maxTokens,
      'stream': true,
      'fallbacks': 'default',
      'system': [
        {
          'type': 'text',
          'text': system,
          'cache_control': {'type': 'ephemeral'},
        },
      ],
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
      'output_config': {
        'effort': effort,
        if (schema != null) 'format': {'type': 'json_schema', 'schema': schema},
      },
    };
  }
}
