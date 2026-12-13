import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../../app/widgets/stars_widget.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../controllers/scoring_store.dart';

class ScoringResultComponent extends StatelessWidget {
  const ScoringResultComponent({
    super.key,
    required this.songStore,
    required this.store,
    required this.onSave,
    required this.onAgain,
    required this.onDismiss,
  });

  final PlayAlongStore songStore;
  final ScoringStore store;
  final VoidCallback onSave;
  final VoidCallback onAgain;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([songStore, store]),
      builder: (context, child) {
        final state = songStore.state;

        if (state is! PlayAlongStoreSuccessState) {
          return const SizedBox.shrink();
        }

        final result = state.result;

        if (result == null) {
          return const SizedBox.shrink();
        }

        final l10n = context.l10n;
        final colors = context.colorScheme;

        final saved = store.attempts.contains(result);
        final best =
            saved && result.isBestOf(store.attempts.where((a) => a != result));

        return Material(
          color: colors.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: colors.onSecondaryContainer),
              child: Row(
                spacing: 16,
                children: [
                  Text(
                    '${result.score}',
                    style: context.textTheme.displaySmall?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  if (state.level != null && state.canSaveResult)
                    StarsWidget(
                      stars: LevelEntity.starsFor(result.score),
                      size: 32,
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.x_played_y_missed_z_wrong(
                            result.playedNotes,
                            result.missed,
                            result.wrong,
                          ),
                        ),
                        if (result.letGoEarly > 0)
                          Text(l10n.x_let_go_too_early(result.letGoEarly)),
                        if (store.failure case final failure?)
                          Text(
                            failure.message(context),
                            style: TextStyle(color: colors.error),
                          )
                        else if (!state.canSaveResult)
                          Text(l10n.only_a_whole_run_counts_for_a_level),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onAgain,
                    icon: const Icon(Icons.replay),
                    label: Text(l10n.try_again),
                  ),
                  if (state.canSaveResult)
                    FilledButton.icon(
                      onPressed: saved ? null : onSave,
                      icon: Icon(saved ? Icons.check : Icons.save_outlined),
                      label: Text(
                        best
                            ? l10n.new_best_saved
                            : saved
                            ? l10n.saved
                            : l10n.save_this_attempt,
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.close,
                    onPressed: onDismiss,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
