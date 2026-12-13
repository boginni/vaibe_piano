import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class PitchSettingsDatasource {
  const PitchSettingsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read() async {
    final text = await preferences.getString(
      PreferenceKeyEnum.pitchSettings.key,
    );

    return text == null ? null : jsonDecode(text) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> json) => preferences.setString(
    PreferenceKeyEnum.pitchSettings.key,
    jsonEncode(json),
  );
}
