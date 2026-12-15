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

  @override
  bool operator ==(Object other) =>
      other is SongPlaceEntity &&
      other.quarters == quarters &&
      other.loopStart == loopStart &&
      other.loopEnd == loopEnd &&
      other.parts.length == parts.length &&
      other.parts.containsAll(parts) &&
      other.hands == hands &&
      other.speed == speed &&
      other.noteNames == noteNames &&
      other.zoom == zoom &&
      other.horizontal == horizontal &&
      other.follow == follow &&
      other.trace == trace &&
      other.rightHandHidden == rightHandHidden &&
      other.leftHandHidden == leftHandHidden &&
      other.hiddenParts.length == hiddenParts.length &&
      other.hiddenParts.containsAll(hiddenParts) &&
      other.mode == mode &&
      other.accompaniment == accompaniment &&
      other.restartOnMistakes == restartOnMistakes &&
      other.mutedParts.length == mutedParts.length &&
      other.mutedParts.containsAll(mutedParts);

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
