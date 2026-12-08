import 'package:flutter/foundation.dart';

// The notes played lately, from any input or the song, with when they
// started and ended on its own clock: what rises from the instrument with
// no song open. Written on the notes' path and read every frame by the view;
// a note played tells it (once, like the held notes) so it wakes.
class NoteTrailStore extends ChangeNotifier {
  // Long enough for a note to rise out of sight.
  static const keep = 12.0;

  // Started by the practice controller's init.
  final Stopwatch clock = Stopwatch();
  final List<NoteTrailEntry> notes = [];

  double get now => clock.elapsedMicroseconds / 1e6;

  // Whether every note ended more than `window` seconds ago.
  bool still(double window) {
    final now = this.now;
    return notes.every((n) => n.end != null && now - n.end! > window);
  }

  void played() => notifyListeners();
}

class NoteTrailEntry {
  NoteTrailEntry({required this.note, required this.part, required this.start});

  final int note;

  // The song's instrument playing it; null for the player.
  final String? part;
  final double start;
  double? end;
}
