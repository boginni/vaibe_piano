enum LanguageEnum {
  system(null, null),
  english('en', 'English'),
  portuguese('pt', 'Português');

  const LanguageEnum(this.code, this.nativeName);

  final String? code;
  final String? nativeName;
}
