import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class RecentSongsDatasource {
  const RecentSongsDatasource(this.preferences);

  static const _key = 'recent_songs';

  final SharedPreferencesAsync preferences;

  Future<List<Map<String, dynamic>>> read() async => [
    for (final entry in await preferences.getStringList(_key) ?? const [])
      jsonDecode(entry) as Map<String, dynamic>,
  ];

  Future<void> write(List<Map<String, dynamic>> songs) =>
      preferences.setStringList(_key, [for (final s in songs) jsonEncode(s)]);
}
