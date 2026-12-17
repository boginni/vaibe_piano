import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../controllers/scoring_store.dart';

/// Keeps the run that ended. Always there, disabled while there is none to
/// keep, so nothing moves when the song ends.
class ScoringSaveComponent extends StatelessWidget {
  const ScoringSaveComponent({
    super.key,
    required this.song,
    required this.store,
    required this.onSave,
  });

  final PlayAlongStoreSuccessState song;
  final ScoringStore store;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = song.result;

    final saved = store.attempts.contains(result);
    final best =
        saved && result!.isBestOf(store.attempts.where((a) => a != result));
    final failure = store.failure;
    var saveLabel = l10n.save_this_attempt;

    if (best) {
      saveLabel = l10n.new_best_saved;
    } else if (saved) {
      saveLabel = l10n.saved;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        FilledButton.tonalIcon(
          onPressed: song.canSaveResult && saved == false ? onSave : null,
          icon: Icon(saved ? Icons.check : Icons.save_outlined),
          label: Text(saveLabel),
        ),
        if (failure != null)
          Text(
            failure.message(context),
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.error,
            ),
          )
        else if (result != null && song.canSaveResult == false)
          Text(
            l10n.only_a_whole_run_counts_for_a_level,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
