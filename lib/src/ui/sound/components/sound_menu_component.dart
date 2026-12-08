import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound_entity.dart';
import '../../../domain/dto/entities/sound_family_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';

class SoundMenuComponent extends StatelessWidget {
  const SoundMenuComponent({
    super.key,
    required this.sounds,
    required this.current,
    required this.loading,
    required this.onSelect,
    required this.onChooseSoundFont,
  });

  final List<SoundEntity> sounds;
  final SoundEntity? current;
  final bool loading;

  // Null while no sound is ready.
  final ValueChanged<SoundEntity>? onSelect;
  final VoidCallback? onChooseSoundFont;

  @override
  Widget build(BuildContext context) {
    final onSelect = this.onSelect;
    // Families in the order their first sound appears.
    final families = <SoundFamilyEnum, List<SoundEntity>>{};
    for (final sound in sounds) {
      families.putIfAbsent(sound.family, () => []).add(sound);
    }

    return MenuAnchor(
      menuChildren: [
        for (final MapEntry(key: family, value: members) in families.entries)
          SubmenuButton(
            leadingIcon: _CheckIcon(visible: members.contains(current)),
            menuChildren: [
              for (final sound in members)
                MenuItemButton(
                  leadingIcon: _CheckIcon(visible: sound == current),
                  onPressed: onSelect == null ? null : () => onSelect(sound),
                  child: Text(sound.label(context)),
                ),
            ],
            child: Text(family.label(context)),
          ),
        const Divider(height: 1),
        MenuItemButton(
          leadingIcon: const Icon(Icons.folder_open, size: 18),
          onPressed: onChooseSoundFont,
          child: Text(context.l10n.choose_a_soundfont),
        ),
      ],
      builder: (context, menu, _) => InkWell(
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
                  current?.label(context) ?? context.l10n.sound,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium,
                ),
              ),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckIcon extends StatelessWidget {
  const _CheckIcon({required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.check,
      size: 18,
      color: visible ? null : Colors.transparent,
    );
  }
}
