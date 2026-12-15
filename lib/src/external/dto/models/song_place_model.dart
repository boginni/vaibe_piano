import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/play_along/song_place_entity.dart';

class SongPlaceModel extends SongPlaceEntity {
  const SongPlaceModel({
    required super.quarters,
    required super.loopStart,
    required super.loopEnd,
    required super.parts,
    required super.hands,
    required super.speed,
    required super.noteNames,
    required super.zoom,
    super.horizontal,
    super.follow,
    super.trace,
    super.rightHandHidden,
    super.leftHandHidden,
    super.hiddenParts,
    super.mode,
    super.accompaniment,
    super.restartOnMistakes,
    super.mutedParts,
  });

  factory SongPlaceModel.fromJson(Map<String, dynamic> json) => SongPlaceModel(
    quarters: (json['quarters'] as num).toDouble(),
    loopStart: (json['loopStart'] as num?)?.toDouble(),
    loopEnd: (json['loopEnd'] as num?)?.toDouble(),
    parts: {...(json['parts'] as List).cast<String>()},
    hands:
        PlayAlongHandsEnum.values.asNameMap()[json['hands']] ??
        PlayAlongHandsEnum.both,
    speed: (json['speed'] as num?)?.toDouble() ?? 1,
    noteNames: json['noteNames'] as bool? ?? false,
    zoom: (json['zoom'] as num?)?.toDouble() ?? 1,
    horizontal: json['horizontal'] as bool? ?? false,
    follow: json['follow'] as bool? ?? true,
    trace: json['trace'] as bool? ?? true,
    rightHandHidden: json['rightHandHidden'] as bool? ?? false,
    leftHandHidden: json['leftHandHidden'] as bool? ?? false,
    hiddenParts: {...(json['hiddenParts'] as List? ?? const []).cast<String>()},
    mode:
        PracticeModeEnum.values.asNameMap()[json['mode']] ??
        PracticeModeEnum.wait,
    accompaniment: json['accompaniment'] as bool? ?? false,
    restartOnMistakes: json['restartOnMistakes'] as bool? ?? false,
    mutedParts: {...(json['mutedParts'] as List? ?? const []).cast<String>()},
  );

  static Map<String, dynamic> toJson(SongPlaceEntity place) => {
    'quarters': place.quarters,
    'loopStart': place.loopStart,
    'loopEnd': place.loopEnd,
    'parts': place.parts.toList(),
    'hands': place.hands.name,
    'speed': place.speed,
    'noteNames': place.noteNames,
    'zoom': place.zoom,
    'horizontal': place.horizontal,
    'follow': place.follow,
    'trace': place.trace,
    'rightHandHidden': place.rightHandHidden,
    'leftHandHidden': place.leftHandHidden,
    'hiddenParts': place.hiddenParts.toList(),
    'mode': place.mode.name,
    'accompaniment': place.accompaniment,
    'restartOnMistakes': place.restartOnMistakes,
    'mutedParts': place.mutedParts.toList(),
  };
}
