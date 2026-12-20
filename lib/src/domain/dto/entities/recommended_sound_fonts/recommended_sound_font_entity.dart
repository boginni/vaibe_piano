class RecommendedSoundFontEntity {
  const RecommendedSoundFontEntity({
    required this.title,
    required this.website,
    required this.icon,
    required this.descriptions,
    this.fallbackLanguage = 'en',
  });

  final String title;
  final String website;
  final String? icon;

  /// The [RecommendedSoundFontEntity]'s descriptions, by language code.
  final Map<String, String> descriptions;
  final String fallbackLanguage;

  String descriptionIn(String languageCode) =>
      descriptions[languageCode] ?? descriptions[fallbackLanguage] ?? '';
}
