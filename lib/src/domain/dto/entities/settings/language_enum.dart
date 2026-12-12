enum LanguageEnum {
  system(null),
  english('en'),
  portuguese('pt');

  const LanguageEnum(this.code);

  final String? code;
}
