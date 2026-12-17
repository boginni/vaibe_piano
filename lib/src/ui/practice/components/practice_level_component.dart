import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/level_extensions.dart';
import '../../app/widgets/stars_widget.dart';

class PracticeLevelComponent extends StatelessWidget {
  const PracticeLevelComponent({
    super.key,
    required this.level,
    required this.best,
  });

  final LevelEntity level;
  final int? best;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final [oneStar, twoStars, threeStars] = LevelEntity.starScores;
    final bestScore = best;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(level.title, style: context.textTheme.titleMedium),
        Text('${level.tier.label(context)} · ${level.composer}'),
        Row(
          spacing: 8,
          children: [
            StarsWidget(stars: LevelEntity.starsFor(bestScore ?? 0), size: 28),
            if (bestScore != null) Text(l10n.best_x(bestScore)),
          ],
        ),
        Text(
          '${l10n.levels_are_played_live_stars_at_x_y_and_z(oneStar, twoStars, threeStars)} '
          '${l10n.the_score_counts_timing_wrong_notes_and_holding}',
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
