import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../../domain/dto/entities/note_name_entity.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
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
import 'records/sound_status_record.dart';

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
              builder: (context, child) {
                return MidiInputComponent(
                  status: midiInputStore.status,
                  failure: midiInputStore.failure,
                  onConnect: onConnect,
                  onDisconnect: onDisconnect,
                );
              },
            ),
          ),
          ValueListenableBuilder(
            valueListenable: heldNotesStore,
            builder: (context, held, child) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(
                    (held.notes.toList()..sort())
                        .map((n) => NoteNameEntity(n).named(noteNames))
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
                    builder: (context, child) {
                      return microphoneInputStore.listening
                          ? Tooltip(
                              message: l10n.listening_to_the_microphone,
                              child: Icon(
                                Icons.mic,
                                size: 18,
                                color: context.colorScheme.primary,
                              ),
                            )
                          : const SizedBox.shrink();
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(width: 12),
          ListenableBuilder(
            listenable: Listenable.merge([soundStore, audioOutputStore]),
            builder: (context, child) {
              final status = switch (soundStore.state) {
                SoundStoreSuccessState(:final player) => switch (player) {
                  SoundChannelState(:final loadingSound?) => SoundStatusRecord(
                    name: l10n.loading_x(loadingSound.label(context)),
                    isLoading: true,
                  ),
                  SoundChannelState(:final sound) => SoundStatusRecord(
                    name: sound.label(context),
                    isLoading: false,
                  ),
                },
                SoundStoreLoadingState() => SoundStatusRecord(
                  name: l10n.loading_sounds,
                  isLoading: true,
                ),
                _ => const SoundStatusRecord(name: '–', isLoading: false),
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
                    icon: status.isLoading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: Padding(
                              padding: EdgeInsets.all(2),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : const Icon(Icons.piano, size: 18),
                    label: Text(status.name),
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
