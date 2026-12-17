import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_slot_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/sound_shortcut_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/midi_shortcut_extensions.dart';
import '../../midi_shortcuts/components/midi_sound_shortcut_component.dart';
import '../../midi_shortcuts/controllers/midi_shortcuts_store.dart';
import '../../sound/controllers/sound_store.dart';
import '../../sound_presets/controllers/sound_presets_store.dart';
import 'settings_hot_key_component.dart';
import 'settings_row_component.dart';
import 'settings_section_component.dart';

class SettingsHotKeysComponent extends StatelessWidget {
  const SettingsHotKeysComponent({
    super.key,
    required this.shortcutsStore,
    required this.soundStore,
    required this.presetsStore,
    required this.noteNames,
    required this.onLearn,
    required this.onClear,
    required this.onAddSound,
    required this.onChangeSound,
    required this.onRemoveSound,
    required this.keepLoaded,
    required this.onKeepLoaded,
  });

  static const _soundMemory = 80;

  final MidiShortcutsStore shortcutsStore;
  final SoundStore soundStore;
  final SoundPresetsStore presetsStore;
  final List<String> noteNames;
  final ValueChanged<MidiShortcutSlotEntity> onLearn;
  final ValueChanged<MidiShortcutSlotEntity> onClear;
  final VoidCallback onAddSound;
  final ValueChanged<SoundShortcutEntity> onChangeSound;
  final ValueChanged<int> onRemoveSound;

  /// Whether their sounds are loaded ahead.
  final bool keepLoaded;
  final ValueChanged<bool> onKeepLoaded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return ListenableBuilder(
      listenable: Listenable.merge([shortcutsStore, soundStore, presetsStore]),
      builder: (context, child) {
        final MidiShortcutsStoreState(:shortcuts, learning: learningSlot) =
            shortcutsStore.state;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(
              l10n.a_hot_key_is_anything_your_midi_keyboard_sends,
              style: hint,
            ),
            SettingsSectionComponent(
              title: l10n.sound_hot_keys,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Text(
                    l10n.a_sound_hot_key_changes_your_sound_the_instrument_the_preset_or_both,
                    style: hint,
                  ),

                  for (final sound in shortcuts.sounds)
                    MidiSoundShortcutComponent(
                      shortcut: sound,
                      sounds: switch (soundStore.state) {
                        SoundStoreSuccessState(:final sounds) => sounds,
                        _ => const [],
                      },
                      presets: presetsStore.presets,
                      hotKey: SettingsHotKeyComponent(
                        slot: SoundSlotEntity(sound.id),
                        trigger: sound.trigger,
                        learningSlot: learningSlot,
                        noteNames: noteNames,
                        onLearn: onLearn,
                        onClear: onClear,
                      ),
                      onChanged: onChangeSound,
                      onRemove: () => onRemoveSound(sound.id),
                    ),

                  OutlinedButton.icon(
                    onPressed: onAddSound,
                    icon: const Icon(Icons.add),
                    label: Text(l10n.add_a_sound_hot_key),
                  ),
                  SettingsRowComponent(
                    title: l10n.keep_these_sounds_loaded,
                    explanation: l10n
                        .they_change_at_once_for_about_x_mb_of_memory_each(
                          _soundMemory,
                        ),
                    child: Switch(value: keepLoaded, onChanged: onKeepLoaded),
                  ),
                ],
              ),
            ),
            const Divider(),
            SettingsSectionComponent(
              title: l10n.song_hot_keys,
              child: Column(
                children: [
                  for (final action in MidiShortcutEnum.values)
                    SizedBox(
                      height: 44,
                      child: Row(
                        children: [
                          Expanded(child: Text(action.label(context))),
                          SettingsHotKeyComponent(
                            slot: ActionSlotEntity(action),
                            trigger: shortcuts.actions[action],
                            learningSlot: learningSlot,
                            noteNames: noteNames,
                            onLearn: onLearn,
                            onClear: onClear,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
