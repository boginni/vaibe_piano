import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/settings/language_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_style_enum.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../../app/extensions/context_extensions.dart';
import 'settings_effects_component.dart';
import 'settings_row_component.dart';

class SettingsSuccessComponent extends StatelessWidget {
  const SettingsSuccessComponent({
    super.key,
    required this.settings,
    required this.onThemeMode,
    required this.onLanguage,
    required this.onNaming,
    required this.onEffects,
    required this.onEffectStyle,
    required this.onEffectPace,
    required this.onOnePanel,
    required this.onFastStart,
    required this.onKeepOpen,
  });

  final SettingsEntity settings;
  final ValueChanged<ThemeModeEnum> onThemeMode;
  final ValueChanged<LanguageEnum> onLanguage;
  final ValueChanged<NoteNamingEnum> onNaming;
  final ValueChanged<bool> onEffects;
  final ValueChanged<NoteEffectStyleEnum> onEffectStyle;
  final ValueChanged<NoteEffectPaceEnum> onEffectPace;
  final ValueChanged<bool> onOnePanel;
  final ValueChanged<bool> onFastStart;
  final ValueChanged<bool> onKeepOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = context.textTheme.labelLarge;
    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(l10n.theme, style: label),
        SegmentedButton<ThemeModeEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ThemeModeEnum.system,
              icon: const Icon(Icons.brightness_auto_outlined),
              label: Text(l10n.as_the_system),
            ),
            ButtonSegment(
              value: ThemeModeEnum.light,
              icon: const Icon(Icons.light_mode_outlined),
              label: Text(l10n.light),
            ),
            ButtonSegment(
              value: ThemeModeEnum.dark,
              icon: const Icon(Icons.dark_mode_outlined),
              label: Text(l10n.dark),
            ),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (s) => onThemeMode(s.first),
        ),
        const SizedBox(height: 8),
        Text(l10n.language, style: label),
        SegmentedButton<LanguageEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: LanguageEnum.system,
              label: Text(l10n.as_the_system),
            ),
            for (final language in LanguageEnum.values)
              if (language.nativeName case final nativeName?)
                ButtonSegment(value: language, label: Text(nativeName)),
          ],
          selected: {settings.language},
          onSelectionChanged: (s) => onLanguage(s.first),
        ),
        const SizedBox(height: 8),
        Text(l10n.note_names, style: label),
        SegmentedButton<NoteNamingEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: NoteNamingEnum.letters,
              label: Text(l10n.c_d_e),
            ),
            ButtonSegment(
              value: NoteNamingEnum.solfege,
              label: Text(l10n.do_re_mi),
            ),
          ],
          selected: {settings.naming},
          onSelectionChanged: (s) => onNaming(s.first),
        ),
        Text(l10n.everywhere_a_note_is_shown, style: hint),
        const SizedBox(height: 8),
        SettingsEffectsComponent(
          settings: settings,
          onEffects: onEffects,
          onEffectStyle: onEffectStyle,
          onEffectPace: onEffectPace,
        ),
        const SizedBox(height: 8),
        SettingsRowComponent(
          title: l10n.one_panel_at_a_time,
          explanation: l10n
              .opening_the_view_the_sheet_or_the_metronome_panel_closes_the_others,
          child: Switch(value: settings.onePanel, onChanged: onOnePanel),
        ),
        SettingsRowComponent(
          title: l10n.quick_start,
          explanation:
              l10n.opens_on_the_synth_piano_without_loading_the_soundfont,
          child: Switch(value: settings.fastStart, onChanged: onFastStart),
        ),
        SettingsRowComponent(
          title: l10n.keep_running_in_the_background,
          explanation:
              l10n.closing_the_window_hides_it_and_what_is_playing_goes_on,
          child: Switch(value: settings.keepOpen, onChanged: onKeepOpen),
        ),
      ],
    );
  }
}
