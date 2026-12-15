import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/recommended_sound_fonts/recommended_sound_font_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/failure_extensions.dart';
import '../controllers/recommended_sound_fonts_store.dart';
import 'recommended_sound_font_tile_component.dart';

class RecommendedSoundFontsComponent extends StatelessWidget {
  const RecommendedSoundFontsComponent({
    super.key,
    required this.store,
    required this.onOpen,
  });

  final RecommendedSoundFontsStore store;
  final ValueChanged<RecommendedSoundFontEntity> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    final error = hint?.copyWith(color: context.colorScheme.error);

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        final browserFailure = store.browserFailure;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.where_to_get_more_soundfonts_each_opens_in_your_browser,
              style: hint,
            ),
            switch (store.state) {
              RecommendedSoundFontsStoreInitialState() =>
                const SizedBox.shrink(),
              RecommendedSoundFontsStoreLoadingState() => const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
              RecommendedSoundFontsStoreFailureState(:final failure) => Text(
                failure.message(context),
                style: error,
              ),
              RecommendedSoundFontsStoreSuccessState(:final recommended) =>
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final soundFont in recommended.soundFonts)
                      RecommendedSoundFontTileComponent(
                        soundFont: soundFont,
                        onOpen: () => onOpen(soundFont),
                      ),
                  ],
                ),
            },
            if (browserFailure != null)
              Text(browserFailure.message(context), style: error),
          ],
        );
      },
    );
  }
}
