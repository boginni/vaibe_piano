import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SoundChoiceDatasource {
  const SoundChoiceDatasource(this.preferences);

  static const _key = 'sound_choice';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read() async {
    final saved = await preferences.getString(_key);
    return saved == null ? null : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> choice) =>
      preferences.setString(_key, jsonEncode(choice));
}
