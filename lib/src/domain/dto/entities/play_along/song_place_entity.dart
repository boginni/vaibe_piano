import 'play_along_hands_enum.dart';
import 'practice_mode_enum.dart';

class SongPlaceEntity {
  const SongPlaceEntity({
    required this.quarters,
    required this.loopStart,
    required this.loopEnd,
    required this.parts,
    required this.hands,
    required this.speed,
    required this.noteNames,
    required this.zoom,
    this.horizontal = false,
    this.follow = true,
    this.trace = true,
    this.rightHandHidden = false,
    this.leftHandHidden = false,
    this.hiddenParts = const {},
    this.mode = PracticeModeEnum.wait,
    this.accompaniment = false,
    this.restartOnMistakes = false,
    this.mutedParts = const {},
  });

  final double quarters;
  final double? loopStart;
  final double? loopEnd;
  final Set<String> parts;
  final PlayAlongHandsEnum hands;
  final double speed;
  final bool noteNames;

  final double zoom;

  final bool horizontal;
  final bool follow;
  final bool trace;
  final bool rightHandHidden;
  final bool leftHandHidden;
  final Set<String> hiddenParts;
  final PracticeModeEnum mode;
  final bool accompaniment;
  final bool restartOnMistakes;

  /// The instruments switched off in the playback panel.
  final Set<String> mutedParts;

  /// Everything kept but where the cursor is.
  bool hasSameSettingsAs(SongPlaceEntity otherPlace) =>
      otherPlace.loopStart == loopStart &&
      otherPlace.loopEnd == loopEnd &&
      otherPlace.parts.length == parts.length &&
      otherPlace.parts.containsAll(parts) &&
      otherPlace.hands == hands &&
      otherPlace.speed == speed &&
      otherPlace.noteNames == noteNames &&
      otherPlace.zoom == zoom &&
      otherPlace.horizontal == horizontal &&
      otherPlace.follow == follow &&
      otherPlace.trace == trace &&
      otherPlace.rightHandHidden == rightHandHidden &&
      otherPlace.leftHandHidden == leftHandHidden &&
      otherPlace.hiddenParts.length == hiddenParts.length &&
      otherPlace.hiddenParts.containsAll(hiddenParts) &&
      otherPlace.mode == mode &&
      otherPlace.accompaniment == accompaniment &&
      otherPlace.restartOnMistakes == restartOnMistakes &&
      otherPlace.mutedParts.length == mutedParts.length &&
      otherPlace.mutedParts.containsAll(mutedParts);

  @override
  bool operator ==(Object other) =>
      other is SongPlaceEntity &&
      other.quarters == quarters &&
      hasSameSettingsAs(other);

  @override
  int get hashCode => Object.hash(
    quarters,
    loopStart,
    loopEnd,
    Object.hashAllUnordered(parts),
    hands,
    speed,
    noteNames,
    zoom,
    horizontal,
    follow,
    trace,
    rightHandHidden,
    leftHandHidden,
    Object.hashAllUnordered(hiddenParts),
    mode,
    accompaniment,
    restartOnMistakes,
    Object.hashAllUnordered(mutedParts),
  );
}
