import '../../../domain/dto/entities/note_naming_enum.dart';
import '../../../domain/dto/entities/play_along_hands_enum.dart';
import '../../../domain/dto/entities/song_place_entity.dart';

class SongPlaceModel extends SongPlaceEntity {
  const SongPlaceModel({
    required super.quarters,
    required super.loopStart,
    required super.loopEnd,
    required super.parts,
    required super.hands,
    required super.speed,
    required super.noteNames,
    required super.naming,
    required super.zoom,
    super.horizontal,
    super.follow,
    super.trace,
    super.rightHandHidden,
    super.leftHandHidden,
  });

  factory SongPlaceModel.fromJson(Map<String, dynamic> json) => SongPlaceModel(
    quarters: (json['quarters'] as num).toDouble(),
    loopStart: (json['loopStart'] as num?)?.toDouble(),
    loopEnd: (json['loopEnd'] as num?)?.toDouble(),
    parts: {...(json['parts'] as List).cast<String>()},
    // Kept before these were: as the app starts.
    hands:
        PlayAlongHandsEnum.values.asNameMap()[json['hands']] ??
        PlayAlongHandsEnum.both,
    speed: (json['speed'] as num?)?.toDouble() ?? 1,
    noteNames: json['noteNames'] as bool? ?? false,
    naming:
        NoteNamingEnum.values.asNameMap()[json['naming']] ??
        NoteNamingEnum.letters,
    zoom: (json['zoom'] as num?)?.toDouble() ?? 1,
    horizontal: json['horizontal'] as bool? ?? false,
    follow: json['follow'] as bool? ?? true,
    trace: json['trace'] as bool? ?? true,
    rightHandHidden: json['rightHandHidden'] as bool? ?? false,
    leftHandHidden: json['leftHandHidden'] as bool? ?? false,
  );

  static Map<String, dynamic> toJson(SongPlaceEntity place) => {
    'quarters': place.quarters,
    'loopStart': place.loopStart,
    'loopEnd': place.loopEnd,
    'parts': place.parts.toList(),
    'hands': place.hands.name,
    'speed': place.speed,
    'noteNames': place.noteNames,
    'naming': place.naming.name,
    'zoom': place.zoom,
    'horizontal': place.horizontal,
    'follow': place.follow,
    'trace': place.trace,
    'rightHandHidden': place.rightHandHidden,
    'leftHandHidden': place.leftHandHidden,
  };
}
