import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../app/extensions/context_extensions.dart';

class ScoringAttemptsComponent extends StatelessWidget {
  const ScoringAttemptsComponent({
    super.key,
    required this.attempts,
    required this.onDelete,
  });

  final List<ScoreAttemptEntity> attempts;
  final ValueChanged<ScoreAttemptEntity> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    if (attempts.isEmpty) {
      return Text(l10n.the_attempts_you_save_show_up_here, style: hint);
    }

    final dates = MaterialLocalizations.of(context);

    return Column(
      children: [
        for (final attempt in attempts)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: SizedBox(
              width: 40,
              child: Text(
                '${attempt.score}',
                style: context.textTheme.titleLarge,
              ),
            ),
            title: Text(
              '${dates.formatShortDate(attempt.playedAt)} '
              '${dates.formatTimeOfDay(TimeOfDay.fromDateTime(attempt.playedAt))}',
            ),
            subtitle: Text(_attemptDetails(context, attempt)),
            trailing: IconButton(
              tooltip: l10n.delete_this_attempt,
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => onDelete(attempt),
            ),
          ),
      ],
    );
  }

  static String _attemptDetails(
    BuildContext context,
    ScoreAttemptEntity attempt,
  ) {
    final l10n = context.l10n;

    return [
      l10n.x_played_y_missed_z_wrong(
        attempt.playedNotes,
        attempt.missed,
        attempt.wrong,
      ),
      if (attempt.letGoEarly > 0) l10n.x_let_go_too_early(attempt.letGoEarly),
      if (attempt.letGoLate > 0) l10n.x_let_go_too_late(attempt.letGoLate),
      if (attempt.whole == false)
        l10n.bars_x_to_y(attempt.firstBar, attempt.lastBar),
      if (attempt.speed != 1) l10n.x_percent((attempt.speed * 100).round()),
      ?switch (attempt.hands) {
        PlayAlongHandsEnum.left => l10n.left_hand,
        PlayAlongHandsEnum.right => l10n.right_hand,
        PlayAlongHandsEnum.either || PlayAlongHandsEnum.both => null,
      },
    ].join(' · ');
  }
}
