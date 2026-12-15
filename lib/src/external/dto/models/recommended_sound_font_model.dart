import 'dart:convert';

import '../../../domain/dto/entities/recommended_sound_fonts/recommended_sound_font_entity.dart';

class RecommendedSoundFontModel extends RecommendedSoundFontEntity {
  const RecommendedSoundFontModel({
    required super.title,
    required super.website,
    required super.icon,
    required super.descriptions,
  });

  factory RecommendedSoundFontModel.fromJson(Map<String, dynamic> json) =>
      RecommendedSoundFontModel(
        title: json['title'] as String,
        website: json['website'] as String,
        icon: json['icon'] as String?,
        descriptions: (json['description'] as Map<String, dynamic>).map(
          (language, text) => MapEntry(language, text as String),
        ),
      );

  /// `soundfonts.json` of `app_assets`.
  static List<RecommendedSoundFontEntity> listFromJson(String text) => [
    for (final soundFont
        in (jsonDecode(text) as Map<String, dynamic>)['soundFonts'] as List)
      RecommendedSoundFontModel.fromJson(soundFont as Map<String, dynamic>),
  ];
}
