import 'package:flutter/foundation.dart';

import 'note_naming.dart';
import 'play_along_hands.dart';

// Where practice of a song was left: the step waited on, the loop and the
// parts played (times in quarter notes from its start), the hands, the
// speed, and how its sheet was shown: note names and zoom.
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
  });

  final double quarters;
  final double? loopStart;
  final double? loopEnd;
  final Set<String> parts;
  final PlayAlongHands hands;
  final double speed;
  final bool noteNames;
  final NoteNaming naming;

  // 1 is 100%.
  final double zoom;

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
      other.zoom == zoom;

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
  );
}
