import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../../app/extensions/context_extensions.dart';

class SettingsSuccessComponent extends StatelessWidget {
  const SettingsSuccessComponent({
    super.key,
    required this.settings,
    required this.onNaming,
  });

  final SettingsEntity settings;
  final ValueChanged<NoteNamingEnum> onNaming;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(l10n.note_names, style: context.textTheme.labelLarge),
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
        Text(
          l10n.everywhere_a_note_is_shown,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
