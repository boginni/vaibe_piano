import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../app/extensions/sound_extensions.dart';
import '../../devices/controllers/audio_output_store.dart';
import '../../sound/controllers/sound_store.dart';
import 'records/sound_status_record.dart';

class ShellSoundStatusComponent extends StatelessWidget {
  const ShellSoundStatusComponent({
    super.key,
    required this.soundStore,
    required this.audioOutputStore,
    required this.onOpenSound,
    required this.onOpenSettings,
  });

  final SoundStore soundStore;
  final AudioOutputStore audioOutputStore;
  final VoidCallback onOpenSound;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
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
            audioOutputStore.chosen.of(AudioOutputTargetEnum.mySound)?.name ??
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
    );
  }
}
