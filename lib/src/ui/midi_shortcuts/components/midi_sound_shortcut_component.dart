import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../sound/components/sound_menu_component.dart';
import '../../sound_presets/components/sound_presets_component.dart';

class MidiSoundShortcutComponent extends StatelessWidget {
  const MidiSoundShortcutComponent({
    super.key,
    required this.shortcut,
    required this.sounds,
    required this.presets,
    required this.hotKey,
    required this.onChanged,
    required this.onRemove,
  });

  final SoundShortcutEntity shortcut;
  final List<SoundEntity> sounds;
  final List<SoundPresetEntity> presets;
  final Widget hotKey;
  final ValueChanged<SoundShortcutEntity> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final sound = shortcut.among(sounds);
    final preset = presets.where((p) => p.id == shortcut.preset).firstOrNull;

    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                hotKey,
                const Spacer(),
                IconButton(
                  tooltip: l10n.remove_this_hot_key,
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(width: 88, child: Text(l10n.instrument)),
                Flexible(
                  child: SoundMenuComponent(
                    sounds: sounds,
                    current: sound,
                    loading: false,
                    unset: switch (shortcut.soundName) {
                      final name? when sound == null =>
                        l10n.x_is_not_in_this_soundfont(name),
                      _ => l10n.the_instrument_stays,
                    },
                    onUnset: () => onChanged(shortcut.withSound(null)),
                    soundFontItems: false,
                    onSelect: (choice) => onChanged(shortcut.withSound(choice)),
                    onChooseSoundFont: null,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                SizedBox(width: 88, child: Text(l10n.preset)),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: DropdownButton<String?>(
                      value: preset?.id,
                      isDense: true,
                      underline: const SizedBox.shrink(),
                      focusColor: Colors.transparent,
                      items: [
                        DropdownMenuItem(child: Text(l10n.the_preset_stays)),

                        for (final preset in presets)
                          DropdownMenuItem(
                            value: preset.id,
                            child: Text(
                              SoundPresetsComponent.name(context, preset),
                            ),
                          ),
                      ],
                      onChanged: (id) => onChanged(shortcut.withPreset(id)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
