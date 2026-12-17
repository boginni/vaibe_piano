import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class ScoreAttemptsDatasource {
  const ScoreAttemptsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  /// Every song's attempts, by its path.
  Future<Map<String, List<Map<String, dynamic>>>> read() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.scoreAttempts.key,
    );

    return savedJson == null
        ? {}
        : {
            for (final songAttempts
                in (jsonDecode(savedJson) as Map<String, dynamic>).entries)
              songAttempts.key: (songAttempts.value as List)
                  .cast<Map<String, dynamic>>(),
          };
  }

  Future<void> write(Map<String, List<Map<String, dynamic>>> attempts) =>
      preferences.setString(
        PreferenceKeyEnum.scoreAttempts.key,
        jsonEncode(attempts),
      );
}
