import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class MidiShortcutsDatasource {
  const MidiShortcutsDatasource(this.preferences);

  static const _key = 'midi_shortcuts';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> shortcuts) =>
      preferences.setString(_key, jsonEncode(shortcuts));
}
