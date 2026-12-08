import 'package:shared_preferences/shared_preferences.dart';

// The output chosen, by name (ids shift between runs); none for the system
// default.
class AudioOutputChoiceDatasource {
  const AudioOutputChoiceDatasource(this.preferences);

  static const _key = 'audio_output';

  final SharedPreferencesAsync preferences;

  Future<String?> read() => preferences.getString(_key);

  Future<void> write(String? name) => name == null
      ? preferences.remove(_key)
      : preferences.setString(_key, name);
}
