import 'note_naming_enum.dart';

class SettingsEntity {
  const SettingsEntity({this.naming = NoteNamingEnum.letters});

  final NoteNamingEnum naming;

  SettingsEntity copyWith({NoteNamingEnum? naming}) =>
      SettingsEntity(naming: naming ?? this.naming);

  @override
  bool operator ==(Object other) =>
      other is SettingsEntity && other.naming == naming;

  @override
  int get hashCode => naming.hashCode;
}
