import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../sound/controllers/sound_store.dart';
import 'settings_section_component.dart';

class SettingsInstrumentsComponent extends StatelessWidget {
  const SettingsInstrumentsComponent({
    super.key,
    required this.soundStore,
    required this.microphoneStore,
    required this.songStore,
    required this.onMatch,
    required this.soundMenu,
    required this.soundControls,
    required this.preset,
  });

  final SoundStore soundStore;
  final MicrophoneInputStore microphoneStore;
  final PlayAlongStore songStore;
  final ValueChanged<bool> onMatch;
  final Widget soundMenu;
  final Widget soundControls;
  final Widget preset;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    return SettingsSectionComponent(
      title: l10n.my_sound,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(l10n.how_the_notes_you_play_sound, style: hint),
          ListenableBuilder(
            listenable: Listenable.merge([
              soundStore,
              microphoneStore,
              songStore,
            ]),
            builder: (context, child) {
              final song = songStore.state;
              final matched = soundStore.matched?.part;
              final name = switch (song) {
                PlayAlongStoreReadyState(song: final open)
                    when matched != null =>
                  open.partName(matched),
                _ => null,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (microphoneStore.listening)
                    Text(
                      l10n.the_notes_the_microphone_hears_do_not_sound,
                      style: hint,
                    ),
                  if (song is PlayAlongStoreReadyState) ...[
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: true,
                          icon: const Icon(Icons.link),
                          label: Text(l10n.selected_instrument),
                          tooltip: l10n.match_the_instrument_you_play,
                        ),
                        ButtonSegment(
                          value: false,
                          icon: const Icon(Icons.tune),
                          label: Text(l10n.custom),
                        ),
                      ],
                      selected: {soundStore.matching},
                      onSelectionChanged: (s) => onMatch(s.first),
                    ),
                    if (soundStore.matching && name != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(l10n.sounds_as_x(name)),
                      ),
                  ],
                  if (!soundStore.matching ||
                      song is! PlayAlongStoreReadyState) ...[
                    const SizedBox(height: 12),
                    soundMenu,
                    soundControls,
                  ],
                  const SizedBox(height: 4),
                  preset,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
