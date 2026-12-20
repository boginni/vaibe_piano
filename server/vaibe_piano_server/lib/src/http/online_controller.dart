import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:vaibe_piano_contracts/vaibe_piano_contracts.dart';

import '../domain/failures/online_failure.dart';
import '../domain/repositories/account_repository.dart';
import '../domain/repositories/assistant_repository.dart';
import '../domain/repositories/usage_repository.dart';

class OnlineController {
  const OnlineController(
    this.accountRepository,
    this.usageRepository,
    this.assistantRepository, {
    required this.allowedOrigin,
    required this.log,
  });

  final AccountRepository accountRepository;
  final UsageRepository usageRepository;
  final AssistantRepository assistantRepository;
  final String allowedOrigin;
  final void Function(String line) log;

  Map<String, String> get _corsHeaders => {
    'access-control-allow-origin': allowedOrigin,
    'access-control-allow-headers': 'authorization, content-type',
    'access-control-allow-methods': 'GET, POST, OPTIONS',
  };

  Handler get handler {
    final router = Router()
      ..get('/health', (Request request) => Response.ok('ok'))
      ..get(
        OnlineRouteEnum.usage.path,
        (Request request) => _answerSignedIn(
          request,
          (accountId) async => usageRepository.usage(accountId),
          (usage) => usage.toJson(),
        ),
      )
      ..post(
        OnlineRouteEnum.fingering.path,
        (Request request) => _answerSignedIn(
          request,
          (accountId) async => assistantRepository.fingering(
            accountId,
            FingeringAskEntity.fromJson(await _bodyOf(request)),
          ),
          (answer) => answer.toJson(),
        ),
      )
      ..post(
        OnlineRouteEnum.variation.path,
        (Request request) => _answerSignedIn(
          request,
          (accountId) async => assistantRepository.variation(
            accountId,
            VariationAskEntity.fromJson(await _bodyOf(request)),
          ),
          (answer) => answer.toJson(),
        ),
      );

    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }

      final response = await router.call(request);

      return response.change(headers: _corsHeaders);
    };
  }

  Future<Response> _answerSignedIn<T>(
    Request request,
    Future<T> Function(String accountId) answer,
    Map<String, dynamic> Function(T answered) toJson,
  ) async {
    try {
      final authorization = request.headers['authorization'] ?? '';
      final hasToken = authorization.startsWith('Bearer ');

      if (hasToken == false) {
        throw const OnlineFailure(OnlineErrorReasonEnum.signedOut);
      }

      final accountId = await accountRepository.accountIdOf(
        authorization.substring('Bearer '.length),
      );
      final answered = await answer(accountId);

      return _jsonResponse(200, toJson(answered));
    } on OnlineFailure catch (failure) {
      if (failure.reason == OnlineErrorReasonEnum.unexpected) {
        log('$failure');
      }

      return _jsonResponse(
        _statusOf(failure.reason),
        OnlineErrorEntity(failure.reason).toJson(),
      );
    } on FormatException catch (failure) {
      return _invalidRequest(failure);
    } on TypeError catch (failure) {
      return _invalidRequest(failure);
    }
  }

  Response _invalidRequest(Object failure) {
    log('Invalid request: $failure');

    return _jsonResponse(
      400,
      const OnlineErrorEntity(OnlineErrorReasonEnum.invalidRequest).toJson(),
    );
  }

  Future<Map<String, dynamic>> _bodyOf(Request request) async =>
      jsonDecode(await request.readAsString()) as Map<String, dynamic>;

  Response _jsonResponse(int status, Map<String, dynamic> body) => Response(
    status,
    body: jsonEncode(body),
    headers: {'content-type': 'application/json'},
  );

  int _statusOf(OnlineErrorReasonEnum reason) => switch (reason) {
    OnlineErrorReasonEnum.signedOut => 401,
    OnlineErrorReasonEnum.accountRequired => 403,
    OnlineErrorReasonEnum.quotaExceeded => 429,
    OnlineErrorReasonEnum.invalidRequest => 400,
    OnlineErrorReasonEnum.refused => 422,
    OnlineErrorReasonEnum.unexpected => 502,
  };
}
