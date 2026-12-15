import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

class SoundFontPreviewLoadingComponent extends StatelessWidget {
  const SoundFontPreviewLoadingComponent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          const CircularProgressIndicator(),
          Text(context.l10n.reading_the_soundfont),
        ],
      ),
    );
  }
}
