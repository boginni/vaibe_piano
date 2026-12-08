import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// The microphone's pitch settings, as JSON; none until they are changed.
class PitchSettingsDatasource {
  const PitchSettingsDatasource(this.preferences);

  static const _key = 'pitch_settings';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read() async {
    final text = await preferences.getString(_key);
    return text == null ? null : jsonDecode(text) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> json) =>
      preferences.setString(_key, jsonEncode(json));
}
