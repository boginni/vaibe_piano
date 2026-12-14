import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/live_score_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../app/extensions/context_extensions.dart';

class ScoringLiveComponent extends StatelessWidget {
  const ScoringLiveComponent({super.key, required this.live, this.result});

  final LiveScoreEntity live;

  /// The run that ended, shown until the next one starts.
  final ScoreAttemptEntity? result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    final result = this.result;

    final started = result != null || live.judged > 0;
    final score = result?.score ?? live.score;
    final letGoEarly = result?.letGoEarly ?? live.letGoEarly;
    final letGoLate = result?.letGoLate ?? live.letGoLate;

    return Row(
      spacing: 16,
      children: [
        SizedBox.square(
          dimension: 72,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 6,
                  backgroundColor: context.colorScheme.surfaceContainerHighest,
                ),
              ),
              Text(
                started ? '$score' : '–',
                style: context.textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(l10n.score, style: context.textTheme.titleSmall),
              Text(
                result != null
                    ? l10n.x_played_y_missed_z_wrong(
                        result.playedNotes,
                        result.missed,
                        result.wrong,
                      )
                    : started
                    ? l10n.x_of_y_played_z_wrong(
                        live.playedNotes,
                        live.judged,
                        live.wrong,
                      )
                    : l10n.play_the_first_note_to_start,
                style: hint,
              ),
              if (letGoEarly > 0)
                Text(
                  l10n.x_let_go_too_early(letGoEarly),
                  style: hint?.copyWith(color: context.colorScheme.error),
                ),
              if (letGoLate > 0)
                Text(
                  l10n.x_let_go_too_late(letGoLate),
                  style: hint?.copyWith(color: context.colorScheme.error),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
