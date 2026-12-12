import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/settings/language_enum.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../../../domain/dto/entities/settings/theme_mode_enum.dart';
import '../../app/extensions/context_extensions.dart';

class SettingsSuccessComponent extends StatelessWidget {
  const SettingsSuccessComponent({
    super.key,
    required this.settings,
    required this.onThemeMode,
    required this.onLanguage,
    required this.onNaming,
    required this.onReverbAdded,
  });

  final SettingsEntity settings;
  final ValueChanged<ThemeModeEnum> onThemeMode;
  final ValueChanged<LanguageEnum> onLanguage;
  final ValueChanged<NoteNamingEnum> onNaming;
  final ValueChanged<bool> onReverbAdded;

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
            const ButtonSegment(
              value: LanguageEnum.english,
              label: Text('English'),
            ),
            const ButtonSegment(
              value: LanguageEnum.portuguese,
              label: Text('Português'),
            ),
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
        Text(l10n.sound, style: label),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: settings.reverbAdded,
          onChanged: onReverbAdded,
          title: Text(l10n.reverb_under_the_note),
          subtitle: Text(
            l10n.each_note_keeps_its_full_strength_and_the_reverb_is_added_under_it_off_the_reverb_takes_part_of_its_place,
          ),
        ),
      ],
    );
  }
}
