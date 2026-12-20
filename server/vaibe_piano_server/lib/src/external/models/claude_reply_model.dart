import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';

class ClaudeReplyModel {
  const ClaudeReplyModel({
    required this.text,
    required this.stopReason,
    required this.inputTokens,
    required this.outputTokens,
  });

  static ClaudeReplyModel fromEvents(Iterable<Map<String, dynamic>> events) {
    final text = StringBuffer();
    var stopReason = '';
    var inputTokens = 0;
    var outputTokens = 0;

    for (final event in events) {
      switch (event['type']) {
        case 'message_start':
          final message = event['message'] as Map<String, dynamic>;
          final usage = message['usage'] as Map<String, dynamic>;

          inputTokens = _inputTokensOf(usage);
          outputTokens = usage['output_tokens'] as int? ?? 0;
        case 'content_block_delta':
          final delta = event['delta'] as Map<String, dynamic>;

          if (delta['type'] == 'text_delta') {
            text.write(delta['text'] as String);
          }

        case 'message_delta':
          final delta = event['delta'] as Map<String, dynamic>;
          final usage = event['usage'] as Map<String, dynamic>? ?? const {};

          stopReason = delta['stop_reason'] as String? ?? stopReason;
          outputTokens = usage['output_tokens'] as int? ?? outputTokens;
        case 'error':
          throw OnlineFailure(OnlineErrorReasonEnum.unexpected, '$event');
      }
    }

    return ClaudeReplyModel(
      text: text.toString(),
      stopReason: stopReason,
      inputTokens: inputTokens,
      outputTokens: outputTokens,
    );
  }

  static int _inputTokensOf(Map<String, dynamic> usage) {
    final uncached = usage['input_tokens'] as int? ?? 0;
    final cacheWritten = usage['cache_creation_input_tokens'] as int? ?? 0;
    final cacheRead = usage['cache_read_input_tokens'] as int? ?? 0;

    return uncached + cacheWritten + cacheRead;
  }

  final String text;
  final String stopReason;
  final int inputTokens;
  final int outputTokens;

  bool get isRefused => stopReason == 'refusal';

  bool get isComplete => stopReason == 'end_turn';

  void checkAnswered() {
    if (isRefused) {
      throw const OnlineFailure(OnlineErrorReasonEnum.refused);
    }

    if (isComplete == false) {
      throw OnlineFailure(
        OnlineErrorReasonEnum.unexpected,
        'Claude stopped with $stopReason',
      );
    }
  }
}
