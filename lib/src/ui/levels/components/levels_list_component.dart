import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/levels/level_progress_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/level_extensions.dart';
import '../../app/widgets/stars_widget.dart';

class LevelsListComponent extends StatelessWidget {
  const LevelsListComponent({
    super.key,
    required this.levels,
    required this.current,
    required this.onOpen,
    required this.preview,
  });

  final List<LevelProgressEntity> levels;
  final LevelEntity? current;
  final ValueChanged<LevelEntity> onOpen;
  final Widget Function(LevelEntity level) preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListView.builder(
      itemCount: levels.length,
      itemBuilder: (context, i) {
        final LevelProgressEntity(:level, best: bestScore, :stars) = levels[i];

        return Column(
          children: [
            ListTile(
              selected: level.id == current?.id,
              selectedTileColor: context.colorScheme.secondaryContainer,
              leading: SizedBox(
                width: 28,
                child: Text(
                  '${level.number}',
                  textAlign: TextAlign.end,
                  style: context.textTheme.titleMedium,
                ),
              ),
              title: Text(level.title, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${level.tier.label(context)} · ${level.composer}',
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StarsWidget(stars: stars),
                  if (bestScore != null)
                    Text(
                      l10n.best_x(bestScore),
                      style: context.textTheme.labelSmall,
                    ),
                ],
              ),
              onTap: () => onOpen(level),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 56, right: 16),
              child: preview(level),
            ),
          ],
        );
      },
    );
  }
}
