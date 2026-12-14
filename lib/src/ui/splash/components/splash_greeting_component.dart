import 'package:app_assets/app_assets.dart';
import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/splash/day_part_enum.dart';
import '../../app/extensions/context_extensions.dart';

class SplashGreetingComponent extends StatelessWidget {
  const SplashGreetingComponent({super.key, required this.dayPart});

  final DayPartEnum dayPart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Image.asset(
            AppAssetsImages.vaibePianoIconPng,
            width: 72,
            height: 72,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 12),
          Text(
            switch (dayPart) {
              DayPartEnum.morning => l10n.good_morning,
              DayPartEnum.afternoon => l10n.good_afternoon,
              DayPartEnum.evening => l10n.good_evening,
            },
            style: context.textTheme.displaySmall,
          ),
          Text(
            l10n.welcome_to_vaibe_piano,
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const SizedBox(width: 240, child: LinearProgressIndicator()),
          Text(
            l10n.getting_your_sound_ready,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
