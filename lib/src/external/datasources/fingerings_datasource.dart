import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class FingeringsDatasource {
  const FingeringsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, String>> read(String path) async {
    final song = (await _all())[path] as Map<String, dynamic>?;
    return {...?song?.cast<String, String>()};
  }

  Future<void> write(String path, Map<String, String> fingers) async {
    final all = await _all();
    if (fingers.isEmpty) {
      all.remove(path);
    } else {
      all[path] = fingers;
    }
    await preferences.setString(
      PreferenceKeyEnum.fingerings.key,
      jsonEncode(all),
    );
  }

  Future<Map<String, dynamic>?> readRequest() =>
      _json(PreferenceKeyEnum.fingeringRequest.key);

  Future<void> writeRequest(Map<String, dynamic> request) => preferences
      .setString(PreferenceKeyEnum.fingeringRequest.key, jsonEncode(request));

  Future<Map<String, dynamic>?> readRetry() =>
      _json(PreferenceKeyEnum.fingeringRetry.key);

  Future<void> writeRetry(Map<String, dynamic>? retry) => retry == null
      ? preferences.remove(PreferenceKeyEnum.fingeringRetry.key)
      : preferences.setString(
          PreferenceKeyEnum.fingeringRetry.key,
          jsonEncode(retry),
        );

  Future<Map<String, dynamic>?> _json(String key) async {
    final saved = await preferences.getString(key);
    return saved == null ? null : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _all() async {
    final saved = await preferences.getString(PreferenceKeyEnum.fingerings.key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }
}
