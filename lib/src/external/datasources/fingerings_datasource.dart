import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// Per song file, a finger per note key (see FingeringScoreModel.key), and
// the fingering requests whose answers are still to come.
class FingeringsDatasource {
  const FingeringsDatasource(this.preferences);

  static const _key = 'fingerings';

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
    await preferences.setString(_key, jsonEncode(all));
  }

  static const _requestKey = 'fingering_request';
  static const _retryKey = 'fingering_retry';

  // The last request copied, to check its answer against.
  Future<Map<String, dynamic>?> readRequest() => _json(_requestKey);

  Future<void> writeRequest(Map<String, dynamic> request) =>
      preferences.setString(_requestKey, jsonEncode(request));

  // The request for the lines the last answer got wrong, until copied.
  Future<Map<String, dynamic>?> readRetry() => _json(_retryKey);

  Future<void> writeRetry(Map<String, dynamic>? retry) => retry == null
      ? preferences.remove(_retryKey)
      : preferences.setString(_retryKey, jsonEncode(retry));

  Future<Map<String, dynamic>?> _json(String key) async {
    final saved = await preferences.getString(key);
    return saved == null ? null : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> _all() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }
}
