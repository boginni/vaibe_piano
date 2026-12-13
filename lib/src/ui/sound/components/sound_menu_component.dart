import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_font_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../app/widgets/menu_check_icon_widget.dart';
import 'records/sound_group_record.dart';

class SoundMenuComponent extends StatelessWidget {
  const SoundMenuComponent({
    super.key,
    required this.sounds,
    required this.current,
    required this.loading,
    required this.onSelect,
    required this.onChooseSoundFont,
    this.soundFonts = const [],
    this.soundFont,
    this.onUseSoundFont,
    this.unset,
    this.onUnset,
    this.soundFontItems = true,
  });

  final List<SoundEntity> sounds;
  final SoundEntity? current;
  final bool loading;

  final ValueChanged<SoundEntity>? onSelect;
  final VoidCallback? onChooseSoundFont;

  final List<SoundFontEntity> soundFonts;

  final SoundFontEntity? soundFont;
  final ValueChanged<SoundFontEntity>? onUseSoundFont;

  /// What it is called with no sound current, and the way back to none.
  final String? unset;
  final VoidCallback? onUnset;

  final bool soundFontItems;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;

    final onUseSoundFont = this.onUseSoundFont;

    final groups = <SoundGroupRecord, List<SoundEntity>>{};

    for (final sound in sounds) {
      groups
          .putIfAbsent(
            SoundGroupRecord(family: sound.family, bank: sound.bank),
            () => [],
          )
          .add(sound);
    }

    return MenuAnchor(
      menuChildren: [
        if (onUnset != null)
          MenuItemButton(
            leadingIcon: MenuCheckIconWidget(visible: current == null),
            onPressed: onUnset,
            child: Text(unset ?? context.l10n.sound),
          ),
        for (final members in groups.values)
          SubmenuButton(
            leadingIcon: MenuCheckIconWidget(
              visible: members.contains(current),
            ),
            menuChildren: [
              for (final sound in members)
                MenuItemButton(
                  leadingIcon: MenuCheckIconWidget(visible: sound == current),
                  onPressed: onSelect == null ? null : () => onSelect(sound),
                  child: Text(sound.label(context)),
                ),
            ],
            child: Text(members.first.groupLabel(context)),
          ),
        if (soundFontItems) const Divider(height: 1),
        if (soundFontItems)
          MenuItemButton(
            leadingIcon: const Icon(Icons.folder_open, size: 18),
            onPressed: onChooseSoundFont,
            child: Text(context.l10n.choose_a_soundfont),
          ),
        if (soundFontItems && soundFonts.isNotEmpty)
          SubmenuButton(
            leadingIcon: const Icon(Icons.history, size: 18),
            menuChildren: [
              for (final recentSoundFont in soundFonts)
                MenuItemButton(
                  leadingIcon: MenuCheckIconWidget(
                    visible: recentSoundFont == soundFont,
                  ),
                  onPressed:
                      onUseSoundFont == null || recentSoundFont == soundFont
                      ? null
                      : () => onUseSoundFont(recentSoundFont),
                  child: Tooltip(
                    message: recentSoundFont.path,
                    child: Text(recentSoundFont.name),
                  ),
                ),
            ],
            child: Text(context.l10n.recent_soundfonts),
          ),
      ],
      builder: (context, menu, _) {
        return InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onSelect != null
              ? () => menu.isOpen ? menu.close() : menu.open()
              : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                if (loading)
                  const SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(
                    Icons.piano,
                    size: 18,
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: Text(
                    current?.label(context) ?? unset ?? context.l10n.sound,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium,
                  ),
                ),
                const Icon(Icons.arrow_drop_down),
              ],
            ),
          ),
        );
      },
    );
  }
}
