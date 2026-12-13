final class SoundFontEntity {
  const SoundFontEntity(this.path);

  final String path;

  String get name => path.split(RegExp(r'[/\\]')).last;

  @override
  bool operator ==(Object other) =>
      other is SoundFontEntity && other.path == path;

  @override
  int get hashCode => path.hashCode;
}
