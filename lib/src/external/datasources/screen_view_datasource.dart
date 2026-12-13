import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class ScreenViewDatasource {
  const ScreenViewDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.screenView.key,
    );

    return savedJson == null
        ? {}
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> view) =>
      preferences.setString(PreferenceKeyEnum.screenView.key, jsonEncode(view));
}
