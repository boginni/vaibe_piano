import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class SongPlacesDatasource {
  const SongPlacesDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read(String path) async =>
      (await _readAll())[path] as Map<String, dynamic>?;

  Future<void> write(String path, Map<String, dynamic> place) async {
    final allPlaces = await _readAll();

    allPlaces[path] = place;
    await preferences.setString(
      PreferenceKeyEnum.songPlaces.key,
      jsonEncode(allPlaces),
    );
  }

  Future<Map<String, dynamic>> _readAll() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.songPlaces.key,
    );

    return savedJson == null
        ? {}
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }
}
