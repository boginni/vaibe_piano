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

  // The splash loads them before the shell asks again: loading them twice
  // would flash the default theme.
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
      _save(settings.copyWith(naming: naming));

  Future<void> setMicrophone(bool listening) =>
      _save(settings.copyWith(microphone: listening));

  Future<void> setThemeMode(ThemeModeEnum mode) =>
      _save(settings.copyWith(themeMode: mode));

  Future<void> setLanguage(LanguageEnum language) =>
      _save(settings.copyWith(language: language));

  Future<void> setReverbAdded(bool added) =>
      _save(settings.copyWith(reverbAdded: added));

  Future<void> setEffects(bool on) => _save(settings.copyWith(effects: on));

  Future<void> setComputerKeyboard(bool on) =>
      _save(settings.copyWith(computerKeyboard: on));

  Future<void> setOnePanel(bool on) => _save(settings.copyWith(onePanel: on));

  Future<void> setFastStart(bool on) => _save(settings.copyWith(fastStart: on));

  Future<void> setKeepOpen(bool on) => _save(settings.copyWith(keepOpen: on));

  Future<void> setKeepSoundsLoaded(bool on) =>
      _save(settings.copyWith(keepSoundsLoaded: on));

  Future<void> _save(SettingsEntity changed) async {
    final saved = await repository.save(changed);
    if (saved.isFailure) {
      store.state = SettingsStoreState.failure(saved.failure);
      saved.failure.throwError();
    }
    store.state = SettingsStoreState.success(changed);
  }
}
