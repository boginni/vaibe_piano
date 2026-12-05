import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SoundPresetsDatasource {
  const SoundPresetsDatasource(this.preferences);

  static const _key = 'sound_presets';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> presets) =>
      preferences.setString(_key, jsonEncode(presets));
}
