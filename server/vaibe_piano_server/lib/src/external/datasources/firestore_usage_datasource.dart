import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../../domain/failures/online_failure.dart';
import '../models/usage_count_model.dart';
import 'usage_datasource.dart';

class FirestoreUsageDatasource implements UsageDatasource {
  const FirestoreUsageDatasource(this.client, {required this.projectId});

  static const _collection = 'token_usage';

  final http.Client client;
  final String projectId;

  String get _databaseName => 'projects/$projectId/databases/(default)';

  String _documentName(String counterId) =>
      '$_databaseName/documents/$_collection/$counterId';

  Uri get _commitUrl => Uri.parse(
    'https://firestore.googleapis.com/v1/$_databaseName/documents:commit',
  );

  @override
  Future<UsageCountModel> read(String counterId) async {
    final documentUrl = Uri.parse(
      'https://firestore.googleapis.com/v1/${_documentName(counterId)}',
    );
    final response = await client.get(documentUrl);

    if (response.statusCode == 404) {
      return UsageCountModel.none;
    }

    _checkAnswer(response);

    final document = jsonDecode(response.body) as Map<String, dynamic>;
    final fields = document['fields'] as Map<String, dynamic>? ?? const {};

    int count(String field) {
      final fieldJson = fields[field] as Map<String, dynamic>?;

      return int.parse(fieldJson?['integerValue'] as String? ?? '0');
    }

    return UsageCountModel(
      inputTokens: count('input_tokens'),
      outputTokens: count('output_tokens'),
      reservedTokens: count('reserved_tokens'),
      version: document['updateTime'] as String?,
    );
  }

  @override
  Future<bool> replaceIfUnchanged(
    String counterId,
    UsageCountModel counts,
  ) async {
    final version = counts.version;
    final precondition = version == null
        ? {'exists': false}
        : {'updateTime': version};
    final response = await client.post(
      _commitUrl,
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'writes': [
          {
            'update': {
              'name': _documentName(counterId),
              'fields': {
                'input_tokens': {'integerValue': '${counts.inputTokens}'},
                'output_tokens': {'integerValue': '${counts.outputTokens}'},
                'reserved_tokens': {'integerValue': '${counts.reservedTokens}'},
              },
            },
            'currentDocument': precondition,
          },
        ],
      }),
    );
    final isChangedMeanwhile =
        response.statusCode == 409 ||
        response.body.contains('FAILED_PRECONDITION');

    if (isChangedMeanwhile) {
      return false;
    }

    _checkAnswer(response);

    return true;
  }

  @override
  Future<void> add(
    String counterId, {
    required int inputTokens,
    required int outputTokens,
    required int reservedTokens,
  }) async {
    Map<String, dynamic> increment(String field, int tokens) => {
      'fieldPath': field,
      'increment': {'integerValue': '$tokens'},
    };

    final response = await client.post(
      _commitUrl,
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'writes': [
          {
            'transform': {
              'document': _documentName(counterId),
              'fieldTransforms': [
                increment('input_tokens', inputTokens),
                increment('output_tokens', outputTokens),
                increment('reserved_tokens', reservedTokens),
              ],
            },
          },
        ],
      }),
    );

    _checkAnswer(response);
  }

  void _checkAnswer(http.Response response) {
    if (response.statusCode != 200) {
      throw OnlineFailure(
        OnlineErrorReasonEnum.unexpected,
        'Firestore answered ${response.statusCode}: ${response.body}',
      );
    }
  }
}
