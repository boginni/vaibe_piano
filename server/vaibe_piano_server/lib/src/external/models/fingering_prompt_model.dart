import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import 'claude_ask_model.dart';

class FingeringPromptModel {
  const FingeringPromptModel(this.ask);

  static const maxRequestCharacters = 40000;

  static const _system = '''
You suggest piano fingering for students. The request lists the notes and says exactly how the answer must be written.
Answer in that format and nothing else: no greeting, no markdown fences, no notes before or after it. Write an explanation only when the request asks for one, where it asks for it.''';

  final FingeringAskEntity ask;

  bool get isTooLong => ask.request.length > maxRequestCharacters;

  ClaudeAskModel claudeAsk({required int maxTokens}) => ClaudeAskModel(
    system: _system,
    prompt: ask.request,
    maxTokens: maxTokens,
    effort: 'medium',
  );
}
