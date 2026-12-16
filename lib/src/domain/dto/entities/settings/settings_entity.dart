import 'language_enum.dart';
import 'note_effect_pace_enum.dart';
import 'note_effect_style_enum.dart';
import 'note_naming_enum.dart';
import 'theme_mode_enum.dart';

class SettingsEntity {
  const SettingsEntity({
    this.naming = NoteNamingEnum.letters,
    this.microphone = false,
    this.reverbAdded = false,
    this.themeMode = ThemeModeEnum.system,
    this.language = LanguageEnum.system,
    this.effects = true,
    this.effectStyle = NoteEffectStyleEnum.glow,
    this.effectPace = NoteEffectPaceEnum.together,
    this.computerKeyboard = true,
    this.onePanel = false,
    this.fastStart = false,
    this.keepOpen = false,
    this.keepSoundsLoaded = false,
  });

  final NoteNamingEnum naming;

  /// Whether the microphone listens, from the start.
  final bool microphone;

  /// Whether the reverb is added under each note, the note kept at full
  /// strength, instead of taking its place in part.
  final bool reverbAdded;

  final ThemeModeEnum themeMode;

  final LanguageEnum language;

  /// Whether light is drawn where each note is played.
  final bool effects;

  final NoteEffectStyleEnum effectStyle;

  final NoteEffectPaceEnum effectPace;

  /// Whether the computer's keys play notes.
  final bool computerKeyboard;

  /// Whether opening a panel under the song bar shuts the others.
  final bool onePanel;

  /// Whether it starts on the synth piano, the SoundFont left unread.
  final bool fastStart;

  /// Whether closing the window asks first.
  final bool keepOpen;

  /// Whether the hot keys' sounds are loaded ahead.
  final bool keepSoundsLoaded;

  SettingsEntity copyWith({
    NoteNamingEnum? naming,
    bool? microphone,
    bool? reverbAdded,
    ThemeModeEnum? themeMode,
    LanguageEnum? language,
    bool? effects,
    NoteEffectStyleEnum? effectStyle,
    NoteEffectPaceEnum? effectPace,
    bool? computerKeyboard,
    bool? onePanel,
    bool? fastStart,
    bool? keepOpen,
    bool? keepSoundsLoaded,
  }) => SettingsEntity(
    naming: naming ?? this.naming,
    microphone: microphone ?? this.microphone,
    reverbAdded: reverbAdded ?? this.reverbAdded,
    themeMode: themeMode ?? this.themeMode,
    language: language ?? this.language,
    effects: effects ?? this.effects,
    effectStyle: effectStyle ?? this.effectStyle,
    effectPace: effectPace ?? this.effectPace,
    computerKeyboard: computerKeyboard ?? this.computerKeyboard,
    onePanel: onePanel ?? this.onePanel,
    fastStart: fastStart ?? this.fastStart,
    keepOpen: keepOpen ?? this.keepOpen,
    keepSoundsLoaded: keepSoundsLoaded ?? this.keepSoundsLoaded,
  );

  @override
  bool operator ==(Object other) =>
      other is SettingsEntity &&
      other.naming == naming &&
      other.microphone == microphone &&
      other.reverbAdded == reverbAdded &&
      other.themeMode == themeMode &&
      other.language == language &&
      other.effects == effects &&
      other.effectStyle == effectStyle &&
      other.effectPace == effectPace &&
      other.computerKeyboard == computerKeyboard &&
      other.onePanel == onePanel &&
      other.fastStart == fastStart &&
      other.keepOpen == keepOpen &&
      other.keepSoundsLoaded == keepSoundsLoaded;

  @override
  int get hashCode => Object.hash(
    naming,
    microphone,
    reverbAdded,
    themeMode,
    language,
    effects,
    effectStyle,
    effectPace,
    computerKeyboard,
    onePanel,
    fastStart,
    keepOpen,
    keepSoundsLoaded,
  );
}
