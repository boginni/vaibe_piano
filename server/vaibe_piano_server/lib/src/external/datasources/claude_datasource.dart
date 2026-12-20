import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';
import '../models/claude_ask_model.dart';
import '../models/claude_reply_model.dart';

class ClaudeDatasource {
  const ClaudeDatasource(
    this.client, {
    required this.apiKey,
    required this.model,
  });

  static final _messagesUrl = Uri.parse(
    'https://api.anthropic.com/v1/messages',
  );

  final http.Client client;
  final String apiKey;
  final String model;

  Future<ClaudeReplyModel> ask(ClaudeAskModel claudeAsk) async {
    final request = http.Request('POST', _messagesUrl)
      ..headers.addAll({
        'content-type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2026-10-21',
        'anthropic-beta': 'server-side-fallback-2026-07-01',
      })
      ..body = jsonEncode(claudeAsk.bodyFor(model));
    final response = await client.send(request);

    if (response.statusCode != 200) {
      final errorBody = await response.stream.bytesToString();

      throw OnlineFailure(
        OnlineErrorReasonEnum.unexpected,
        'Claude answered ${response.statusCode}: $errorBody',
      );
    }

    final eventLines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .where((line) => line.startsWith('data:'));
    final events = await eventLines
        .map((line) => jsonDecode(line.substring(5)) as Map<String, dynamic>)
        .toList();

    return ClaudeReplyModel.fromEvents(events);
  }
}
