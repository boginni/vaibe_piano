import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/settings/language_enum.dart';
import '../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../domain/dto/entities/settings/note_effect_style_enum.dart';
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
      final savedSettings = await datasource.read();
      const defaults = SettingsEntity();

      return Result.success(
        SettingsEntity(
          naming:
              NoteNamingEnum.values.asNameMap()[savedSettings['naming']] ??
              defaults.naming,
          microphone:
              savedSettings['microphone'] as bool? ?? defaults.microphone,
          reverbAdded:
              savedSettings['reverb_added'] as bool? ?? defaults.reverbAdded,
          themeMode:
              ThemeModeEnum.values.asNameMap()[savedSettings['theme_mode']] ??
              defaults.themeMode,
          language:
              LanguageEnum.values.asNameMap()[savedSettings['language']] ??
              defaults.language,
          effects: savedSettings['effects'] as bool? ?? defaults.effects,
          effectStyle:
              NoteEffectStyleEnum.values
                  .asNameMap()[savedSettings['effect_style']] ??
              defaults.effectStyle,
          effectPace:
              NoteEffectPaceEnum.values
                  .asNameMap()[savedSettings['effect_pace']] ??
              defaults.effectPace,
          computerKeyboard:
              savedSettings['computer_keyboard'] as bool? ??
              defaults.computerKeyboard,
          onePanel: savedSettings['one_panel'] as bool? ?? defaults.onePanel,
          fastStart: savedSettings['fast_start'] as bool? ?? defaults.fastStart,
          keepOpen: savedSettings['keep_open'] as bool? ?? defaults.keepOpen,
          keepSoundsLoaded:
              savedSettings['keep_sounds_loaded'] as bool? ??
              defaults.keepSoundsLoaded,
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
        'effect_style': settings.effectStyle.name,
        'effect_pace': settings.effectPace.name,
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
