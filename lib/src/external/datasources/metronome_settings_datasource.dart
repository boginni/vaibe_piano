import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class MetronomeSettingsDatasource {
  const MetronomeSettingsDatasource(this.preferences);

  static const _key = 'metronome';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> settings) =>
      preferences.setString(_key, jsonEncode(settings));
}
