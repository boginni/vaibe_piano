import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class MidiShortcutsDatasource {
  const MidiShortcutsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final saved = await preferences.getString(
      PreferenceKeyEnum.midiShortcuts.key,
    );
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> shortcuts) => preferences.setString(
    PreferenceKeyEnum.midiShortcuts.key,
    jsonEncode(shortcuts),
  );
}
