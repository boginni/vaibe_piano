import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PracticeViewDatasource {
  const PracticeViewDatasource(this.preferences);

  static const _key = 'practice_view';

  final SharedPreferencesAsync preferences;

  Future<Map<String, dynamic>> read() async {
    final saved = await preferences.getString(_key);
    return saved == null ? {} : jsonDecode(saved) as Map<String, dynamic>;
  }

  Future<void> write(Map<String, dynamic> view) =>
      preferences.setString(_key, jsonEncode(view));
}
