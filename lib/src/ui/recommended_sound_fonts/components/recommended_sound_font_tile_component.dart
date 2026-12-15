import 'package:flutter/material.dart';

import '../../../domain/dto/entities/recommended_sound_fonts/recommended_sound_font_entity.dart';
import '../../app/extensions/context_extensions.dart';

/// The website's own icon, or a globe when it can't be had (offline).
class RecommendedSoundFontTileComponent extends StatelessWidget {
  const RecommendedSoundFontTileComponent({
    super.key,
    required this.soundFont,
    required this.onOpen,
    this.iconSize = 32,
  });

  final RecommendedSoundFontEntity soundFont;
  final VoidCallback onOpen;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final icon = soundFont.icon;

    final globe = Icon(Icons.public, size: iconSize);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox.square(
        dimension: iconSize,
        child: icon == null
            ? globe
            : Image.network(
                icon,
                width: iconSize,
                height: iconSize,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return globe;
                },
              ),
      ),
      title: Text(soundFont.title),
      subtitle: Text(
        soundFont.descriptionIn(Localizations.localeOf(context).languageCode),
      ),
      trailing: Icon(
        Icons.open_in_new,
        size: 18,
        color: context.colorScheme.onSurfaceVariant,
      ),
      onTap: onOpen,
    );
  }
}
