import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class FingeringsDatasource {
  const FingeringsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, String>> read(String path) async {
    final song = (await _readAll())[path] as Map<String, dynamic>?;

    return {...?song?.cast<String, String>()};
  }

  Future<void> write(String path, Map<String, String> fingers) async {
    final allFingerings = await _readAll();

    if (fingers.isEmpty) {
      allFingerings.remove(path);
    } else {
      allFingerings[path] = fingers;
    }

    await preferences.setString(
      PreferenceKeyEnum.fingerings.key,
      jsonEncode(allFingerings),
    );
  }

  Future<Map<String, dynamic>?> readRequest() =>
      _readJson(PreferenceKeyEnum.fingeringRequest.key);

  Future<void> writeRequest(Map<String, dynamic> request) => preferences
      .setString(PreferenceKeyEnum.fingeringRequest.key, jsonEncode(request));

  Future<Map<String, dynamic>?> readRetry() =>
      _readJson(PreferenceKeyEnum.fingeringRetry.key);

  Future<void> writeRetry(Map<String, dynamic>? retry) => retry == null
      ? preferences.remove(PreferenceKeyEnum.fingeringRetry.key)
      : preferences.setString(
          PreferenceKeyEnum.fingeringRetry.key,
          jsonEncode(retry),
        );

  Future<Map<String, dynamic>?> _readJson(String preferenceKey) async {
    final savedJson = await preferences.getString(preferenceKey);

    return savedJson == null
        ? null
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _readAll() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.fingerings.key,
    );

    return savedJson == null
        ? {}
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }
}
