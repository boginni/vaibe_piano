import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
import '../extensions/context_extensions.dart';

class StarsWidget extends StatelessWidget {
  const StarsWidget({super.key, required this.stars, this.size = 20});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < LevelEntity.starScores.length; i++)
          Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < stars
                ? context.colorScheme.primary
                : context.colorScheme.outlineVariant,
          ),
      ],
    );
  }
}
