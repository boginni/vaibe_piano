import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

// Per song file, where its practice was left (SongPlaceModel).
class SongPlacesDatasource {
  const SongPlacesDatasource(this.preferences);

  static const _key = 'song_places';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read(String path) async =>
      (await _all())[path] as Map<String, dynamic>?;

  Future<void> write(String path, Map<String, dynamic> place) async {
    final all = await _all();
    all[path] = place;
    await preferences.setString(_key, jsonEncode(all));
  }

  Future<Map<String, dynamic>> _all() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }
}
