import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along_hands_enum.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../controllers/play_along_view_store.dart';

// How the song helps you practise: accompaniment and restarting on
// mistakes. The fingering is in the view panel.
class PlayAlongPracticeComponent extends StatelessWidget {
  const PlayAlongPracticeComponent({
    super.key,
    required this.song,
    required this.parts,
    required this.view,
    required this.onAccompaniment,
    required this.onRestartOnMistakes,
  });

  final SongEntity song;
  final Set<String> parts;
  final PlayAlongViewStoreState view;
  final ValueChanged<bool> onAccompaniment;
  final ValueChanged<bool> onRestartOnMistakes;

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
