import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class SongPlacesDatasource {
  const SongPlacesDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read(String path) async =>
      (await _all())[path] as Map<String, dynamic>?;

  Future<void> write(String path, Map<String, dynamic> place) async {
    final all = await _all();
    all[path] = place;
    await preferences.setString(
      PreferenceKeyEnum.songPlaces.key,
      jsonEncode(all),
    );
  }

  Future<Map<String, dynamic>> _all() async {
    final saved = await preferences.getString(PreferenceKeyEnum.songPlaces.key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }
}
