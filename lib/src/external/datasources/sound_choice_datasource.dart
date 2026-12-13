import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../dto/enums/preference_key_enum.dart';

class SoundChoiceDatasource {
  const SoundChoiceDatasource(this.preferences);

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>?> read() async {
    final savedJson = await preferences.getString(
      PreferenceKeyEnum.soundChoice.key,
    );

    return savedJson == null
        ? null
        : jsonDecode(savedJson) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> choice) => preferences.setString(
    PreferenceKeyEnum.soundChoice.key,
    jsonEncode(choice),
  );
}
