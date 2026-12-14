import 'dart:math' as math;

import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../play_along/components/play_along_practice_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../../scoring/components/scoring_attempts_component.dart';
import '../../scoring/components/scoring_live_component.dart';
import '../../scoring/components/scoring_save_component.dart';
import '../../scoring/controllers/scoring_store.dart';
import '../../shell/components/shell_panel_section_component.dart';
import 'practice_level_component.dart';

/// What matters most first: how the song is practised and how it goes, then
/// who plays what, then the scores kept.
class PracticeSongComponent extends StatelessWidget {
  const PracticeSongComponent({
    super.key,
    required this.songStore,
    required this.sheetStore,
    required this.scoringStore,
    required this.parts,
    required this.pick,
    required this.onAccompaniment,
    required this.onRestartOnMistakes,
    required this.onMode,
    required this.onSaveResult,
    required this.onDeleteAttempt,
  });

  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final ScoringStore scoringStore;
  final Widget parts;

  final Widget pick;
  final ValueChanged<bool> onAccompaniment;
  final ValueChanged<bool> onRestartOnMistakes;
  final ValueChanged<PracticeModeEnum> onMode;
  final VoidCallback onSaveResult;
  final ValueChanged<ScoreAttemptEntity> onDeleteAttempt;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([songStore, sheetStore, scoringStore]),
      builder: (context, child) {
        final state = songStore.state;

        if (state is! PlayAlongStoreSuccessState) {
          return pick;
        }

        final l10n = context.l10n;

        final view = sheetStore.state;
        final level = state.level;

        final attempts = scoringStore.attempts;
        final live = level != null || view.mode == PracticeModeEnum.live;

        final score = [
          ScoringLiveComponent(live: state.live, result: state.result),
          ScoringSaveComponent(
            song: state,
            store: scoringStore,
            onSave: onSaveResult,
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pick,
            if (level != null)
              ShellPanelSectionComponent(
                icon: Icons.emoji_events_outlined,
                title: l10n.level_x(level.number),
                children: [
                  PracticeLevelComponent(
                    level: level,
                    best: attempts.isEmpty
                        ? null
                        : attempts.map((a) => a.score).reduce(math.max),
                  ),
                  ...score,
                ],
              )
            else ...[
              ShellPanelSectionComponent(
                icon: Icons.school_outlined,
                title: l10n.how_to_practise,
                children: [
                  PlayAlongPracticeComponent(
                    song: state.song,
                    parts: state.parts,
                    view: view,
                    onAccompaniment: onAccompaniment,
                    onRestartOnMistakes: onRestartOnMistakes,
                    onMode: onMode,
                  ),
                  if (live) ...score,
                ],
              ),
              parts,
            ],
            if (live || attempts.isNotEmpty) ...[
              const Divider(),
              ShellPanelSectionComponent(
                icon: Icons.leaderboard_outlined,
                title: l10n.saved_attempts,
                children: [
                  Text(
                    l10n.your_best_attempt_is_always_saved,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  ScoringAttemptsComponent(
                    attempts: attempts,
                    onDelete: onDeleteAttempt,
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
