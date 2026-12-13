import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/live_score_entity.dart';
import '../../app/extensions/context_extensions.dart';

class ScoringLiveComponent extends StatelessWidget {
  const ScoringLiveComponent({super.key, required this.live});

  final LiveScoreEntity live;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );
    final started = live.judged > 0;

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
                  value: live.score / 100,
                  strokeWidth: 6,
                  backgroundColor: context.colorScheme.surfaceContainerHighest,
                ),
              ),
              Text(
                started ? '${live.score}' : '–',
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
                started
                    ? l10n.x_of_y_played_z_wrong(
                        live.playedNotes,
                        live.judged,
                        live.wrong,
                      )
                    : l10n.play_the_first_note_to_start,
                style: hint,
              ),
              if (live.letGoEarly > 0)
                Text(
                  l10n.x_let_go_too_early(live.letGoEarly),
                  style: hint?.copyWith(color: context.colorScheme.error),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
