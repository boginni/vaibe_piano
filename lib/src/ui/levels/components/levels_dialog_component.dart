import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../controllers/levels_store.dart';
import 'levels_failure_component.dart';
import 'levels_list_component.dart';
import 'levels_loading_component.dart';

class LevelsDialogComponent extends StatelessWidget {
  const LevelsDialogComponent({
    super.key,
    required this.store,
    required this.onOpen,
  });

  final LevelsStore store;
  final ValueChanged<LevelEntity> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final [one, two, three] = LevelEntity.starScores;
    return AlertDialog(
      title: ValueListenableBuilder(
        valueListenable: store,
        builder: (context, state, child) => Row(
          children: [
            Expanded(child: Text(l10n.levels)),
            if (state case LevelsStoreReadyState(:final levels, :final stars))
              Text(
                l10n.x_of_y_stars(
                  stars,
                  levels.length * LevelEntity.starScores.length,
                ),
                style: context.textTheme.titleSmall,
              ),
          ],
        ),
      ),
      content: SizedBox(
        width: 560,
        height: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              l10n.levels_are_played_live_stars_at_x_y_and_z(one, two, three),
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            Expanded(
              // The tiles' ink needs a material inside the dialog's clip.
              child: Material(
                type: MaterialType.transparency,
                child: ValueListenableBuilder(
                  valueListenable: store,
                  builder: (context, state, child) => switch (state) {
                    LevelsStoreInitialState() => const SizedBox.shrink(),
                    LevelsStoreLoadingState() => const LevelsLoadingComponent(),
                    LevelsStoreFailureState(:final failure) =>
                      LevelsFailureComponent(failure: failure),
                    LevelsStoreReadyState(:final levels) => LevelsListComponent(
                      levels: levels,
                      onOpen: onOpen,
                    ),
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
