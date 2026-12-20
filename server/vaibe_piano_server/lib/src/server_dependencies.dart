import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:shelf/shelf.dart';

import 'domain/entities/server_settings_entity.dart';
import 'external/datasources/claude_datasource.dart';
import 'external/datasources/firebase_account_datasource.dart';
import 'external/datasources/firestore_usage_datasource.dart';
import 'external/datasources/memory_usage_datasource.dart';
import 'external/datasources/usage_datasource.dart';
import 'external/repositories/account_repository_impl.dart';
import 'external/repositories/assistant_repository_impl.dart';
import 'external/repositories/usage_repository_impl.dart';
import 'external/stores/memory_usage_store.dart';
import 'http/online_controller.dart';

class ServerDependencies {
  const ServerDependencies(this.settings, {required this.log});

  final ServerSettingsEntity settings;
  final void Function(String line) log;

  Future<Handler> handler({required String serviceAccountJson}) async {
    final client = http.Client();
    final UsageDatasource usageDatasource;

    if (settings.storesUsageInMemory) {
      usageDatasource = MemoryUsageDatasource(MemoryUsageStore());
    } else {
      final firestoreClient = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(serviceAccountJson),
        const ['https://www.googleapis.com/auth/datastore'],
      );

      usageDatasource = FirestoreUsageDatasource(
        firestoreClient,
        projectId: settings.firebaseProjectId,
      );
    }

    final usageRepository = UsageRepositoryImpl(
      usageDatasource,
      monthlyLimit: settings.monthlyTokenLimit,
      now: DateTime.now,
    );
    final controller = OnlineController(
      AccountRepositoryImpl(
        FirebaseAccountDatasource(client, apiKey: settings.firebaseApiKey),
      ),
      usageRepository,
      AssistantRepositoryImpl(
        ClaudeDatasource(
          client,
          apiKey: settings.anthropicApiKey,
          model: settings.claudeModel,
        ),
        usageRepository,
        fingeringMaxTokens: settings.fingeringMaxTokens,
        variationMaxTokens: settings.variationMaxTokens,
      ),
      allowedOrigin: settings.allowedOrigin,
      log: log,
    );

    return controller.handler;
  }
}
