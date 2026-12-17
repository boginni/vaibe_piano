import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class SoundPresetsDatasource {
  const SoundPresetsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() =>
      _readMap(PreferenceKeyEnum.soundPresets.key);

  Future<void> write(Map<String, dynamic> presets) => preferences.setString(
    PreferenceKeyEnum.soundPresets.key,
    jsonEncode(presets),
  );

  Future<Map<String, dynamic>> readBuiltIn() =>
      _readMap(PreferenceKeyEnum.soundPresetsBuiltIn.key);

  Future<void> writeBuiltIn(Map<String, dynamic> presets) =>
      preferences.setString(
        PreferenceKeyEnum.soundPresetsBuiltIn.key,
        jsonEncode(presets),
      );

  Future<List<String>> readRecent() async =>
      await preferences.getStringList(
        PreferenceKeyEnum.soundPresetsRecent.key,
      ) ??
      [];

  Future<void> writeRecent(List<String> ids) =>
      preferences.setStringList(PreferenceKeyEnum.soundPresetsRecent.key, ids);

  Future<Map<String, dynamic>> _readMap(String preferenceKey) async {
    final savedJson = await preferences.getString(preferenceKey);

    return savedJson == null
        ? {}
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }
}
