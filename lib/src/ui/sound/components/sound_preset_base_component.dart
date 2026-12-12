import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/synth_channel_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../sound_presets/components/sound_presets_component.dart';
import '../../sound_presets/controllers/sound_presets_store.dart';
import '../controllers/sound_store.dart';

// The preset a channel's controls started from, and whether they were
// changed since without being saved into it.
class SoundPresetBaseComponent extends StatelessWidget {
  const SoundPresetBaseComponent({
    super.key,
    required this.soundStore,
    required this.presetsStore,
    required this.channel,
  });

  final SoundStore soundStore;
  final SoundPresetsStore presetsStore;
  final SynthChannelEntity channel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([soundStore, presetsStore]),
    builder: (context, child) {
      final l10n = context.l10n;
      final channelState = switch (soundStore.state) {
        SoundStoreReadyState(:final channels) => channels[channel],
        _ => null,
      };
      if (channelState == null) {
        return const SizedBox.shrink();
      }
      final preset = presetsStore.presets
          .where((p) => p.id == channelState.preset)
          .firstOrNull;
      final String label;
      if (preset == null) {
        label = l10n.no_preset;
      } else {
        final name = SoundPresetsComponent.name(context, preset);
        label = l10n.preset_x(
          preset.matches(channelState.controls) ? name : l10n.x_edited(name),
        );
      }
      return Text(
        label,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      );
    },
  );
}
