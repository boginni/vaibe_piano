import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class RecentSongsDatasource {
  const RecentSongsDatasource(this.preferences);

  static const _key = 'recent_songs';
  static const _openKey = 'song_open';

  final SharedPreferencesAsync preferences;

  Future<List<Map<String, dynamic>>> read() async => [
    for (final entry in await preferences.getStringList(_key) ?? const [])
      jsonDecode(entry) as Map<String, dynamic>,
  ];

  // Whether the latest song was still open when the app last quit; null
  // before this was kept, read as open.
  Future<bool?> readOpen() => preferences.getBool(_openKey);

  Future<void> writeOpen(bool open) => preferences.setBool(_openKey, open);

  Future<void> write(List<Map<String, dynamic>> songs) =>
      preferences.setStringList(_key, [for (final s in songs) jsonEncode(s)]);
}
