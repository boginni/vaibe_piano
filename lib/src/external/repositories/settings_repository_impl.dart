import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/settings/language_enum.dart';
import '../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../../domain/dto/entities/settings/settings_entity.dart';
import '../../domain/failures/settings_failure.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl(this.datasource);

  final SettingsDatasource datasource;

  @override
  Future<Result<SettingsEntity>> load() async {
    try {
      final saved = await datasource.read();
      const defaults = SettingsEntity();
      return Result.success(
        SettingsEntity(
          naming:
              NoteNamingEnum.values.asNameMap()[saved['naming']] ??
              defaults.naming,
          microphone: saved['microphone'] as bool? ?? defaults.microphone,
          reverbAdded: saved['reverb_added'] as bool? ?? defaults.reverbAdded,
          themeMode:
              ThemeModeEnum.values.asNameMap()[saved['theme_mode']] ??
              defaults.themeMode,
          language:
              LanguageEnum.values.asNameMap()[saved['language']] ??
              defaults.language,
          effects: saved['effects'] as bool? ?? defaults.effects,
          computerKeyboard:
              saved['computer_keyboard'] as bool? ?? defaults.computerKeyboard,
          onePanel: saved['one_panel'] as bool? ?? defaults.onePanel,
          fastStart: saved['fast_start'] as bool? ?? defaults.fastStart,
          keepOpen: saved['keep_open'] as bool? ?? defaults.keepOpen,
          keepSoundsLoaded:
              saved['keep_sounds_loaded'] as bool? ?? defaults.keepSoundsLoaded,
        ),
      );
    } catch (e, s) {
      return Result.failure(SettingsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(SettingsEntity settings) async {
    try {
      await datasource.write({
        'naming': settings.naming.name,
        'microphone': settings.microphone,
        'reverb_added': settings.reverbAdded,
        'theme_mode': settings.themeMode.name,
        'language': settings.language.name,
        'effects': settings.effects,
        'computer_keyboard': settings.computerKeyboard,
        'one_panel': settings.onePanel,
        'fast_start': settings.fastStart,
        'keep_open': settings.keepOpen,
        'keep_sounds_loaded': settings.keepSoundsLoaded,
      });
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SettingsFailure(e, s));
    }
  }
}
