import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ScoreAttemptsDatasource {
  const ScoreAttemptsDatasource(this.preferences);

  static const _key = 'score_attempts';

  final SharedPreferencesAsync preferences;

  // Every song's attempts, by its path.
  Future<Map<String, List<Map<String, dynamic>>>> read() async {
    final saved = await preferences.getString(_key);
    return saved == null
        ? {}
        : {
            for (final MapEntry(:key, :value)
                in (jsonDecode(saved) as Map<String, dynamic>).entries)
              key: (value as List).cast<Map<String, dynamic>>(),
          };
  }

  Future<void> write(Map<String, List<Map<String, dynamic>>> attempts) =>
      preferences.setString(_key, jsonEncode(attempts));
}
