import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/sound_extensions.dart';
import 'records/sound_group_record.dart';

/// The SoundFont's sounds by family, each heard while it is held.
class SoundFontPreviewSoundsComponent extends StatelessWidget {
  const SoundFontPreviewSoundsComponent({
    super.key,
    required this.sounds,
    required this.hearing,
    required this.onStartHearing,
    required this.onStopHearing,
  });

  final List<SoundEntity> sounds;
  final SoundEntity? hearing;
  final ValueChanged<SoundEntity> onStartHearing;
  final VoidCallback onStopHearing;

  @override
  Widget build(BuildContext context) {
    final groups = <SoundGroupRecord, List<SoundEntity>>{};

    for (final sound in sounds) {
      groups
          .putIfAbsent(
            SoundGroupRecord(family: sound.family, bank: sound.bank),
            () => [],
          )
          .add(sound);
    }

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: Text(
            context.l10n.hold_a_sound_to_hear_it,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        for (final members in groups.values) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
            child: Text(
              members.first.groupLabel(context),
              style: context.textTheme.titleSmall?.copyWith(
                color: context.colorScheme.primary,
              ),
            ),
          ),

          for (final sound in members)
            Listener(
              onPointerDown: (_) => onStartHearing(sound),
              onPointerUp: (_) => onStopHearing(),
              onPointerCancel: (_) => onStopHearing(),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                leading: Icon(
                  sound == hearing ? Icons.volume_up : Icons.play_arrow,
                ),
                title: Text(sound.label(context)),
                selected: sound == hearing,
                onTap: () {},
              ),
            ),
        ],
      ],
    );
  }
}
