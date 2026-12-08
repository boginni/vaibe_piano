import 'package:sheet_music/sheet_music.dart';

// What you play, drawn on the sheet as you play it: one line through the
// notes, broken only by more than a beat of silence. The strokes grow every
// frame, so they are kept apart from PlayAlongStore and the sheet repaints
// them from `sheet` alone. Nothing else draws the rest, so changing it tells
// no one.
class PlayAlongTraceStore {
  final sheet = ScoreTraceStore();

  // Lines and chord notes finished since practice last started.
  final List<ScoreTraceEntity> done = [];

  // The line being drawn: (quarter notes, pitch as a MIDI number with its
  // cents), through the note played last.
  final List<(double, double)> line = [];

  // The note the line follows while it is held, and its pitch now.
  int? lead;
  double leadPitch = 0;

  // Since the line's last note was let go: a beat of it ends the line.
  Stopwatch silence = Stopwatch();

  // Notes held under the line's (a chord), each its own flat stroke.
  final Map<int, List<(double, double)>> others = {};
}
