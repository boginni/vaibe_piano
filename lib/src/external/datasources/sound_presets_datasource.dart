import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SoundPresetsDatasource {
  const SoundPresetsDatasource(this.preferences);

  static const _key = 'sound_presets';
  static const _builtInKey = 'sound_presets_built_in';
  static const _recentKey = 'sound_presets_recent';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() => _readMap(_key);

  Future<void> write(Map<String, dynamic> presets) =>
      preferences.setString(_key, jsonEncode(presets));

  Future<Map<String, dynamic>> readBuiltIn() => _readMap(_builtInKey);

  Future<void> writeBuiltIn(Map<String, dynamic> presets) =>
      preferences.setString(_builtInKey, jsonEncode(presets));

  Future<List<String>> readRecent() async =>
      await preferences.getStringList(_recentKey) ?? [];

  Future<void> writeRecent(List<String> ids) =>
      preferences.setStringList(_recentKey, ids);

  Future<Map<String, dynamic>> _readMap(String key) async {
    final saved = await preferences.getString(key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }
}
