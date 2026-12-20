import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_style_enum.dart';
import '../../../domain/dto/entities/settings/language_enum.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../../../domain/repositories/settings_repository.dart';
import 'settings_store.dart';

class SettingsController {
  const SettingsController(this.repository, {required this.store});

  final SettingsRepository repository;
  final SettingsStore store;

  SettingsEntity get settings => switch (store.state) {
    SettingsStoreSuccessState(:final settings) => settings,
    _ => const SettingsEntity(),
  };

  /// Loads the settings unless [SettingsStore] has them, lest the theme flash.
  Future<void> init() async {
    if (store.state is SettingsStoreSuccessState) {
      return;
    }

    store.state = SettingsStoreState.loading();

    final result = await repository.load();

    if (result.isFailure) {
      store.state = SettingsStoreState.failure(result.failure);
      result.failure.throwError();
    }

    store.state = SettingsStoreState.success(result.success);
  }

  Future<void> setNaming(NoteNamingEnum naming) =>
      _saveSettings(settings.copyWith(naming: naming));

  Future<void> setMicrophone(bool isListening) =>
      _saveSettings(settings.copyWith(microphone: isListening));

  Future<void> setThemeMode(ThemeModeEnum mode) =>
      _saveSettings(settings.copyWith(themeMode: mode));

  Future<void> setLanguage(LanguageEnum language) =>
      _saveSettings(settings.copyWith(language: language));

  Future<void> setReverbAdded(bool isAdded) =>
      _saveSettings(settings.copyWith(reverbAdded: isAdded));

  Future<void> setEffects(bool isOn) =>
      _saveSettings(settings.copyWith(effects: isOn));

  Future<void> setEffectStyle(NoteEffectStyleEnum style) =>
      _saveSettings(settings.copyWith(effectStyle: style));

  Future<void> setEffectPace(NoteEffectPaceEnum pace) =>
      _saveSettings(settings.copyWith(effectPace: pace));

  Future<void> setComputerKeyboard(bool isOn) =>
      _saveSettings(settings.copyWith(computerKeyboard: isOn));

  Future<void> setOnePanel(bool isOn) =>
      _saveSettings(settings.copyWith(onePanel: isOn));

  Future<void> setFastStart(bool isOn) =>
      _saveSettings(settings.copyWith(fastStart: isOn));

  Future<void> setKeepOpen(bool isOn) =>
      _saveSettings(settings.copyWith(keepOpen: isOn));

  Future<void> setKeepSoundsLoaded(bool isOn) =>
      _saveSettings(settings.copyWith(keepSoundsLoaded: isOn));

  Future<void> _saveSettings(SettingsEntity changedSettings) async {
    final saveResult = await repository.save(changedSettings);

    if (saveResult.isFailure) {
      store.state = SettingsStoreState.failure(saveResult.failure);
      saveResult.failure.throwError();
    }

    store.state = SettingsStoreState.success(changedSettings);
  }
}
