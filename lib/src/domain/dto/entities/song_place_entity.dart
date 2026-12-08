import 'package:flutter/foundation.dart';

import 'note_naming_enum.dart';
import 'play_along_hands_enum.dart';

// Where practice of a song was left: the step waited on, the loop and the
// parts played (times in quarter notes from its start), the hands, the
// speed, and how its sheet was shown: note names, zoom, one line or lines
// down the page, and which hand's staves were hidden.
class SongPlaceEntity {
  const SongPlaceEntity({
    required this.quarters,
    required this.loopStart,
    required this.loopEnd,
    required this.parts,
    required this.hands,
    required this.speed,
    required this.noteNames,
    required this.naming,
    required this.zoom,
    this.horizontal = false,
    this.follow = true,
    this.trace = true,
    this.rightHandHidden = false,
    this.leftHandHidden = false,
  });

  final double quarters;
  final double? loopStart;
  final double? loopEnd;
  final Set<String> parts;
  final PlayAlongHandsEnum hands;
  final double speed;
  final bool noteNames;
  final NoteNamingEnum naming;

  // 1 is 100%.
  final double zoom;

  final bool horizontal;
  final bool follow;
  final bool trace;
  final bool rightHandHidden;
  final bool leftHandHidden;

  @override
  bool operator ==(Object other) =>
      other is SongPlaceEntity &&
      other.quarters == quarters &&
      other.loopStart == loopStart &&
      other.loopEnd == loopEnd &&
      setEquals(other.parts, parts) &&
      other.hands == hands &&
      other.speed == speed &&
      other.noteNames == noteNames &&
      other.naming == naming &&
      other.zoom == zoom &&
      other.horizontal == horizontal &&
      other.follow == follow &&
      other.trace == trace &&
      other.rightHandHidden == rightHandHidden &&
      other.leftHandHidden == leftHandHidden;

  @override
  int get hashCode => Object.hash(
    quarters,
    loopStart,
    loopEnd,
    Object.hashAllUnordered(parts),
    hands,
    speed,
    noteNames,
    naming,
    zoom,
    horizontal,
    follow,
    trace,
    rightHandHidden,
    leftHandHidden,
  );
}
