import 'language_enum.dart';
import 'note_naming_enum.dart';
import 'theme_mode_enum.dart';

class SettingsEntity {
  const SettingsEntity({
    this.naming = NoteNamingEnum.letters,
    this.microphone = false,
    this.reverbAdded = false,
    this.themeMode = ThemeModeEnum.system,
    this.language = LanguageEnum.system,
  });

  final NoteNamingEnum naming;

  // Whether the microphone listens, from the start.
  final bool microphone;

  // Whether the reverb is added under each note, the note kept at full
  // strength, instead of taking its place in part.
  final bool reverbAdded;

  final ThemeModeEnum themeMode;

  final LanguageEnum language;

  SettingsEntity copyWith({
    NoteNamingEnum? naming,
    bool? microphone,
    bool? reverbAdded,
    ThemeModeEnum? themeMode,
    LanguageEnum? language,
  }) => SettingsEntity(
    naming: naming ?? this.naming,
    microphone: microphone ?? this.microphone,
    reverbAdded: reverbAdded ?? this.reverbAdded,
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
  );

  @override
  bool operator ==(Object other) =>
      other is SettingsEntity &&
      other.naming == naming &&
      other.microphone == microphone &&
      other.reverbAdded == reverbAdded &&
      other.themeMode == themeMode &&
      other.language == language;

  @override
  int get hashCode =>
      Object.hash(naming, microphone, reverbAdded, themeMode, language);
}
