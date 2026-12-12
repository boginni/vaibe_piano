import 'package:shared_preferences/shared_preferences.dart';

class AudioOutputChoiceDatasource {
  const AudioOutputChoiceDatasource(this.preferences);

  static const _key = 'audio_output';

  final SharedPreferencesAsync preferences;

  static String _keyOf(String? target) =>
      target == null ? _key : '${_key}_$target';

  // The output chosen for everything, or for one target.
  Future<String?> read([String? target]) =>
      preferences.getString(_keyOf(target));

  Future<void> write(String? name, [String? target]) => name == null
      ? preferences.remove(_keyOf(target))
      : preferences.setString(_keyOf(target), name);
}
