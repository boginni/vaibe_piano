import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/levels_store.dart';
import 'levels_failure_component.dart';
import 'levels_list_component.dart';
import 'levels_loading_component.dart';

/// The tiles' ink needs a Material inside the dialog's clip.
class LevelsDialogComponent extends StatelessWidget {
  const LevelsDialogComponent({
    super.key,
    required this.store,
    required this.current,
    required this.onOpen,
    required this.preview,
  });

  final LevelsStore store;

  /// The one open, if any.
  final LevelEntity? current;
  final ValueChanged<LevelEntity> onOpen;
  final Widget Function(LevelEntity level) preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final [oneStar, twoStars, threeStars] = LevelEntity.starScores;

    final currentLevel = current;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return AlertDialog(
      title: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) {
          final starsText = switch (state) {
            LevelsStoreSuccessState(:final levels, :final stars) =>
              l10n.x_of_y_stars(
                stars,
                levels.length * LevelEntity.starScores.length,
              ),
            _ => null,
          };

          return Row(
            children: [
              Expanded(child: Text(l10n.piano_levels)),
              if (starsText != null)
                Text(starsText, style: context.textTheme.titleSmall),
            ],
          );
        },
      ),
      content: SizedBox(
        width: 560,
        height: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              l10n.levels_are_played_live_stars_at_x_y_and_z(
                oneStar,
                twoStars,
                threeStars,
              ),
              style: hint,
            ),
            Text(
              l10n.the_score_counts_timing_wrong_notes_and_holding,
              style: hint,
            ),
            Text(
              l10n.these_levels_are_for_the_piano_other_instruments_will_have_their_own,
              style: hint,
            ),
            if (currentLevel != null)
              Text(
                l10n.now_level_x_y(currentLevel.number, currentLevel.title),
                style: context.textTheme.titleSmall?.copyWith(
                  color: context.colorScheme.primary,
                ),
              ),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: ValueListenableBuilder(
                  valueListenable: store,
                  builder: (context, state, child) {
                    return switch (state) {
                      LevelsStoreInitialState() => const SizedBox.shrink(),
                      LevelsStoreLoadingState() =>
                        const LevelsLoadingComponent(),
                      LevelsStoreFailureState(:final failure) =>
                        LevelsFailureComponent(failure: failure),
                      LevelsStoreSuccessState(:final levels) =>
                        LevelsListComponent(
                          levels: levels,
                          current: currentLevel,
                          onOpen: onOpen,
                          preview: preview,
                        ),
                    };
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
