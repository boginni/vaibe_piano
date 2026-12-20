import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/play_along/song_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/play_along_view_store.dart';

class PlayAlongPracticeComponent extends StatelessWidget {
  const PlayAlongPracticeComponent({
    super.key,
    required this.song,
    required this.parts,
    required this.view,
    required this.onAccompaniment,
    required this.onRestartOnMistakes,
    required this.onMode,
  });

  final SongEntity song;
  final Set<String> parts;
  final PlayAlongViewStoreState view;
  final ValueChanged<bool> onAccompaniment;
  final ValueChanged<bool> onRestartOnMistakes;
  final ValueChanged<PracticeModeEnum> onMode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isOneHand =
        view.hands == PlayAlongHandsEnum.right ||
        view.hands == PlayAlongHandsEnum.left;
    final isAccompanying =
        song.instruments.any((i) => !parts.contains(i.part)) ||
        (isOneHand && song.hasHands(parts));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        SegmentedButton<PracticeModeEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: PracticeModeEnum.wait,
              icon: const Icon(Icons.pause_circle_outline),
              label: Text(l10n.wait_for_my_notes),
            ),
            ButtonSegment(
              value: PracticeModeEnum.live,
              icon: const Icon(Icons.speed),
              label: Text(l10n.live),
            ),
          ],
          selected: {view.mode},
          onSelectionChanged: (s) => onMode(s.first),
        ),
        Text(
          switch (view.mode) {
            PracticeModeEnum.wait =>
              l10n.the_song_waits_on_each_note_until_you_play_it,
            PracticeModeEnum.live =>
              l10n.the_song_runs_in_tempo_and_your_precision_is_scored,
          },
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (isAccompanying)
              FilterChip(
                avatar: const Icon(Icons.headphones),
                label: Text(l10n.accompaniment),
                tooltip: l10n
                    .the_song_plays_the_instruments_and_the_hand_you_are_not_practising,
                selected: view.accompaniment,
                onSelected: onAccompaniment,
              ),
            if (view.mode == PracticeModeEnum.wait)
              FilterChip(
                avatar: const Icon(Icons.replay),
                label: Text(l10n.restart_on_mistakes),
                tooltip: l10n.a_wrong_note_sounds_letting_go_of_it_goes_back,
                selected: view.restartOnMistakes,
                onSelected: onRestartOnMistakes,
              ),
          ],
        ),
      ],
    );
  }
}
