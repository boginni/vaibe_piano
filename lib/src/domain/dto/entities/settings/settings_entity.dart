import 'note_naming_enum.dart';

class SettingsEntity {
  const SettingsEntity({
    this.naming = NoteNamingEnum.letters,
    this.microphone = false,
  });

  final NoteNamingEnum naming;

  // Whether the microphone listens, from the start.
  final bool microphone;

  SettingsEntity copyWith({NoteNamingEnum? naming, bool? microphone}) =>
      SettingsEntity(
        naming: naming ?? this.naming,
        microphone: microphone ?? this.microphone,
      );

  @override
  bool operator ==(Object other) =>
      other is SettingsEntity &&
      other.naming == naming &&
      other.microphone == microphone;

  @override
  int get hashCode => Object.hash(naming, microphone);
}
