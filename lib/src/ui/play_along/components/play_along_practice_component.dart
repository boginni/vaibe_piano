import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along_hands_enum.dart';
import '../../../domain/dto/entities/practice_mode_enum.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../controllers/play_along_view_store.dart';

// How you practise: the song waiting on your notes or running in tempo,
// accompaniment and restarting on mistakes (only while it waits).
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
    // Something to accompany: an instrument you don't play, or the other
    // hand when you practise one.
    final oneHand =
        view.hands == PlayAlongHandsEnum.right ||
        view.hands == PlayAlongHandsEnum.left;
    final accompanies =
        song.instruments.any((i) => !parts.contains(i.part)) ||
        (oneHand && song.hasHands(parts));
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
              tooltip: l10n.the_song_waits_on_each_note_until_you_play_it,
            ),
            ButtonSegment(
              value: PracticeModeEnum.live,
              icon: const Icon(Icons.speed),
              label: Text(l10n.live),
              tooltip: l10n
                  .the_song_runs_in_tempo_from_your_first_note_and_tells_which_notes_came_in_time,
            ),
          ],
          selected: {view.mode},
          onSelectionChanged: (s) => onMode(s.first),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (accompanies)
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
