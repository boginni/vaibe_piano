import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class MetronomeSettingsDatasource {
  const MetronomeSettingsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final saved = await preferences.getString(PreferenceKeyEnum.metronome.key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> settings) => preferences.setString(
    PreferenceKeyEnum.metronome.key,
    jsonEncode(settings),
  );
}
