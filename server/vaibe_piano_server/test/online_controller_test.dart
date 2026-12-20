import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';
import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';
import 'package:vaibe_piano_server/src/external/datasources/claude_datasource.dart';
import 'package:vaibe_piano_server/src/external/datasources/firebase_account_datasource.dart';
import 'package:vaibe_piano_server/src/external/datasources/memory_usage_datasource.dart';
import 'package:vaibe_piano_server/src/external/repositories/account_repository_impl.dart';
import 'package:vaibe_piano_server/src/external/repositories/assistant_repository_impl.dart';
import 'package:vaibe_piano_server/src/external/repositories/usage_repository_impl.dart';
import 'package:vaibe_piano_server/src/external/stores/memory_usage_store.dart';
import 'package:vaibe_piano_server/src/http/online_controller.dart';

String claudeStream(String answer, {String stopReason = 'end_turn'}) {
  final events = [
    {
      'type': 'message_start',
      'message': {
        'usage': {
          'input_tokens': 100,
          'cache_read_input_tokens': 20,
          'output_tokens': 1,
        },
      },
    },
    {
      'type': 'content_block_delta',
      'delta': {'type': 'text_delta', 'text': answer},
    },
    {
      'type': 'message_delta',
      'delta': {'stop_reason': stopReason},
      'usage': {'output_tokens': 30},
    },
  ];

  return events.map((event) => 'data: ${jsonEncode(event)}\n\n').join();
}

class ServerFixtureModel {
  ServerFixtureModel({
    required this.claudeAnswer,
    this.monthlyLimit = 100000,
    this.isGuest = false,
  });

  final String claudeAnswer;
  final int monthlyLimit;
  final bool isGuest;
  final store = MemoryUsageStore();
  final List<Map<String, dynamic>> claudeBodies = [];

  Handler get handler {
    final client = MockClient((request) async {
      final isLookUp = request.url.host == 'identitytoolkit.googleapis.com';

      if (isLookUp) {
        final token = (jsonDecode(request.body) as Map)['idToken'];
        final user = {
          'localId': 'player1',
          if (isGuest == false) 'email': 'player@example.com',
        };

        return token == 'good'
            ? http.Response(
                jsonEncode({
                  'users': [user],
                }),
                200,
              )
            : http.Response('{"error":{"message":"INVALID_ID_TOKEN"}}', 400);
      }

      claudeBodies.add(jsonDecode(request.body) as Map<String, dynamic>);

      return http.Response(claudeAnswer, 200);
    });
    final usageRepository = UsageRepositoryImpl(
      MemoryUsageDatasource(store),
      monthlyLimit: monthlyLimit,
      now: () => DateTime.utc(2026, 12, 18),
    );

    return OnlineController(
      AccountRepositoryImpl(FirebaseAccountDatasource(client, apiKey: 'key')),
      usageRepository,
      AssistantRepositoryImpl(
        ClaudeDatasource(client, apiKey: 'key', model: 'claude-opus-5-5'),
        usageRepository,
        fingeringMaxTokens: 1000,
        variationMaxTokens: 2000,
      ),
      allowedOrigin: '*',
      log: (line) {},
    ).handler;
  }
}

Future<Response> post(
  Handler handler,
  String path,
  Object body, {
  String token = 'good',
}) async => handler(
  Request(
    'POST',
    Uri.parse('http://localhost$path'),
    headers: {'authorization': 'Bearer $token'},
    body: jsonEncode(body),
  ),
);

Future<Map<String, dynamic>> jsonOf(Response response) async =>
    jsonDecode(await response.readAsString()) as Map<String, dynamic>;

void main() {
  test(
    'given a signed-in player when fingering is asked then the answer and the tokens spent come back',
    () async {
      final fixture = ServerFixtureModel(claudeAnswer: claudeStream('1 2 3'));

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.fingering.path,
        const FingeringAskEntity('1.1: C4 D4 E4').toJson(),
      );
      final answer = FingeringAnswerEntity.fromJson(await jsonOf(response));

      expect(response.statusCode, 200);
      expect(answer.answer, '1 2 3');
      expect(answer.usage.inputTokens, 120);
      expect(answer.usage.outputTokens, 30);
      expect(fixture.store.counters.values.single.reservedTokens, 0);
      expect(fixture.claudeBodies.single['fallbacks'], 'default');
    },
  );

  test(
    'given a bad token when anything is asked then it is refused as signed out',
    () async {
      final fixture = ServerFixtureModel(claudeAnswer: claudeStream('1'));

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.fingering.path,
        const FingeringAskEntity('1.1: C4').toJson(),
        token: 'bad',
      );

      expect(response.statusCode, 401);
      expect(fixture.claudeBodies, isEmpty);
    },
  );

  test(
    'given a guest when fingering is asked then an account is required',
    () async {
      final fixture = ServerFixtureModel(
        claudeAnswer: claudeStream('1'),
        isGuest: true,
      );

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.fingering.path,
        const FingeringAskEntity('1.1: C4').toJson(),
      );

      expect(response.statusCode, 403);
    },
  );

  test(
    'given a quota smaller than the most a request costs when asked then Claude is not called',
    () async {
      final fixture = ServerFixtureModel(
        claudeAnswer: claudeStream('1'),
        monthlyLimit: 500,
      );

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.fingering.path,
        const FingeringAskEntity('1.1: C4').toJson(),
      );
      final error = OnlineErrorEntity.fromJson(await jsonOf(response));

      expect(response.statusCode, 429);
      expect(error.reason, OnlineErrorReasonEnum.quotaExceeded);
      expect(fixture.claudeBodies, isEmpty);
    },
  );

  test(
    'given a refusal when fingering is asked then the tokens still count and it says refused',
    () async {
      final fixture = ServerFixtureModel(
        claudeAnswer: claudeStream('', stopReason: 'refusal'),
      );

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.fingering.path,
        const FingeringAskEntity('1.1: C4').toJson(),
      );
      final counts = fixture.store.counters.values.single;

      expect(response.statusCode, 422);
      expect(counts.outputTokens, 30);
      expect(counts.reservedTokens, 0);
    },
  );

  test(
    'given a song when a simpler version is asked then its playable notes come back',
    () async {
      final variationJson = jsonEncode({
        'notes': [
          {'start': 0, 'length': 2, 'pitch': 67, 'hand': 'right'},
          {'start': 0, 'length': 2, 'pitch': 130, 'hand': 'left'},
        ],
      });
      final fixture = ServerFixtureModel(
        claudeAnswer: claudeStream(variationJson),
      );
      const ask = VariationAskEntity(
        title: 'Minuet',
        beatsPerBar: 3,
        sharps: 1,
        direction: VariationDirectionEnum.simpler,
        notes: [
          SongNoteEntity(
            startQuarters: 0,
            lengthQuarters: 1,
            pitch: 67,
            hand: SongHandEnum.right,
          ),
        ],
      );

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.variation.path,
        ask.toJson(),
      );
      final answer = VariationAnswerEntity.fromJson(await jsonOf(response));
      final outputConfig =
          fixture.claudeBodies.single['output_config'] as Map<String, dynamic>;

      expect(response.statusCode, 200);
      expect(answer.notes.single.pitch, 67);
      expect((outputConfig['format'] as Map)['type'], 'json_schema');
    },
  );

  test(
    'given a note off the piano in the song when a variation is asked then the request is invalid',
    () async {
      final fixture = ServerFixtureModel(claudeAnswer: claudeStream('{}'));
      const ask = VariationAskEntity(
        title: 'Minuet',
        beatsPerBar: 3,
        sharps: 0,
        direction: VariationDirectionEnum.harder,
        notes: [
          SongNoteEntity(
            startQuarters: 0,
            lengthQuarters: 1,
            pitch: 5,
            hand: SongHandEnum.left,
          ),
        ],
      );

      final response = await post(
        fixture.handler,
        OnlineRouteEnum.variation.path,
        ask.toJson(),
      );

      expect(response.statusCode, 400);
      expect(fixture.claudeBodies, isEmpty);
    },
  );
}
