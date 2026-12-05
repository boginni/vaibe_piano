import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// Per song file, a finger per note key (see FingeringScoreModel.key).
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

  Future<Map<String, dynamic>> _all() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }
}
