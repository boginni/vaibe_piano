import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../../domain/dto/entities/note_name.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../devices/components/midi_input_component.dart';
import '../../devices/controllers/audio_output_store.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/midi_input_store.dart';
import '../../input/components/sustain_pedal_widget.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../../sound/controllers/sound_store.dart';
import '../controllers/held_notes_store.dart';
import '../../play_along/components/play_along_live_score_component.dart';

class ShellStatusBarComponent extends StatelessWidget {
  const ShellStatusBarComponent({
    super.key,
    required this.midiInputStore,
    required this.heldNotesStore,
    required this.microphoneInputStore,
    required this.soundStore,
    required this.audioOutputStore,
    required this.songStore,
    required this.sheetStore,
    required this.onConnect,
    required this.onDisconnect,
    required this.onOpenSound,
    required this.onOpenSettings,
    required this.noteNames,
  });

  final MidiInputStore midiInputStore;
  final HeldNotesStore heldNotesStore;
  final MicrophoneInputStore microphoneInputStore;
  final SoundStore soundStore;
  final AudioOutputStore audioOutputStore;
  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final ValueChanged<MidiDeviceEntity> onConnect;
  final VoidCallback onDisconnect;
  final VoidCallback onOpenSound;
  final VoidCallback onOpenSettings;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: ListenableBuilder(
              listenable: midiInputStore,
              builder: (context, child) => MidiInputComponent(
                status: midiInputStore.status,
                failure: midiInputStore.failure,
                onConnect: onConnect,
                onDisconnect: onDisconnect,
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: heldNotesStore,
            builder: (context, held, child) => Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Text(
                  (held.notes.toList()..sort())
                      .map((n) => NoteName.named(n, noteNames))
                      .join(' '),
                  style: context.textTheme.titleSmall?.copyWith(
                    color: context.colorScheme.primary,
                  ),
                ),
                if (held.pedalDown) const SustainPedalWidget(pressed: true),
                PlayAlongLiveScoreComponent(
                  songStore: songStore,
                  sheetStore: sheetStore,
                ),
                ListenableBuilder(
                  listenable: microphoneInputStore,
                  builder: (context, child) => microphoneInputStore.listening
                      ? Tooltip(
                          message: l10n.listening_to_the_microphone,
                          child: Icon(
                            Icons.mic,
                            size: 18,
                            color: context.colorScheme.primary,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ListenableBuilder(
            listenable: Listenable.merge([soundStore, audioOutputStore]),
            builder: (context, child) {
              final (name, loading) = switch (soundStore.state) {
                SoundStoreReadyState(:final channels) =>
                  switch (channels[SynthChannelEntity.input]!) {
                    SoundChannelState(:final loadingSound?) => (
                      l10n.loading_x(loadingSound.label(context)),
                      true,
                    ),
                    SoundChannelState(:final sound) => (
                      sound.label(context),
                      false,
                    ),
                  },
                SoundStoreLoadingState() => (l10n.loading_sounds, true),
                _ => ('–', false),
              };
              final output =
                  audioOutputStore.chosen
                      .of(AudioOutputTargetEnum.mySound)
                      ?.name ??
                  l10n.system_default;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton.icon(
                    onPressed: onOpenSound,
                    icon: loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : const Icon(Icons.piano, size: 18),
                    label: Text(name),
                  ),
                  TextButton.icon(
                    onPressed: onOpenSettings,
                    icon: const Icon(Icons.speaker_outlined, size: 18),
                    label: Text(output),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
