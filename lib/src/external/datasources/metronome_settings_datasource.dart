import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class MetronomeSettingsDatasource {
  const MetronomeSettingsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.metronome.key,
    );

    return savedJson == null
        ? {}
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> settings) => preferences.setString(
    PreferenceKeyEnum.metronome.key,
    jsonEncode(settings),
  );
}
