import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class RecentSongsDatasource {
  const RecentSongsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<List<Map<String, dynamic>>> read() async => [
    for (final songJson
        in await preferences.getStringList(PreferenceKeyEnum.recentSongs.key) ??
            const [])
      jsonDecode(songJson) as Map<String, dynamic>,
  ];

  /// Whether the latest song was still open when the app last quit; null
  /// before this was kept, read as open.
  Future<bool?> readOpen() =>
      preferences.getBool(PreferenceKeyEnum.songOpen.key);

  Future<void> writeOpen(bool open) =>
      preferences.setBool(PreferenceKeyEnum.songOpen.key, open);

  Future<void> write(List<Map<String, dynamic>> songs) =>
      preferences.setStringList(PreferenceKeyEnum.recentSongs.key, [
        for (final song in songs) jsonEncode(song),
      ]);
}
