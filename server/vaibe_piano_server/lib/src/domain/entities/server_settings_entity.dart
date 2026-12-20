class ServerSettingsEntity {
  const ServerSettingsEntity({
    required this.port,
    required this.anthropicApiKey,
    required this.claudeModel,
    required this.firebaseApiKey,
    required this.firebaseProjectId,
    required this.serviceAccountPath,
    required this.storesUsageInMemory,
    required this.monthlyTokenLimit,
    required this.fingeringMaxTokens,
    required this.variationMaxTokens,
    required this.allowedOrigin,
  });

  static ServerSettingsEntity fromEnvironment(Map<String, String> environment) {
    String required(String name) {
      final setting = environment[name] ?? '';

      if (setting.isEmpty) {
        throw StateError('$name is not set: see example.env');
      }

      return setting;
    }

    int number(String name, int fallback) =>
        int.tryParse(environment[name] ?? '') ?? fallback;

    final storesUsageInMemory = environment['USAGE_STORE'] == 'memory';

    return ServerSettingsEntity(
      port: number('PORT', 8080),
      anthropicApiKey: required('ANTHROPIC_API_KEY'),
      claudeModel: environment['CLAUDE_MODEL'] ?? 'claude-opus-5-5',
      firebaseApiKey: required('FIREBASE_API_KEY'),
      firebaseProjectId: required('FIREBASE_PROJECT_ID'),
      serviceAccountPath: storesUsageInMemory
          ? ''
          : required('GOOGLE_APPLICATION_CREDENTIALS'),
      storesUsageInMemory: storesUsageInMemory,
      monthlyTokenLimit: number('MONTHLY_TOKEN_LIMIT', 500000),
      fingeringMaxTokens: number('FINGERING_MAX_TOKENS', 16000),
      variationMaxTokens: number('VARIATION_MAX_TOKENS', 64000),
      allowedOrigin: environment['ALLOWED_ORIGIN'] ?? '*',
    );
  }

  final int port;
  final String anthropicApiKey;
  final String claudeModel;
  final String firebaseApiKey;
  final String firebaseProjectId;
  final String serviceAccountPath;
  final bool storesUsageInMemory;
  final int monthlyTokenLimit;
  final int fingeringMaxTokens;
  final int variationMaxTokens;
  final String allowedOrigin;
}
