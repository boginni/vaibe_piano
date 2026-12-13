import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class MidiShortcutsDatasource {
  const MidiShortcutsDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.midiShortcuts.key,
    );

    return savedJson == null
        ? {}
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> shortcuts) => preferences.setString(
    PreferenceKeyEnum.midiShortcuts.key,
    jsonEncode(shortcuts),
  );
}
