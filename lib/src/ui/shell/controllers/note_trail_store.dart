import 'package:flutter/foundation.dart';

class NoteTrailStore extends ChangeNotifier {
  static const keep = 12.0;

  final Stopwatch clock = Stopwatch();
  final List<NoteTrailItemStore> notes = [];

  double get now => clock.elapsedMicroseconds / 1e6;

  bool still(double window) {
    final now = this.now;

    return notes.every((n) => n.end != null && now - n.end! > window);
  }

  void played() => notifyListeners();
}

class NoteTrailItemStore {
  NoteTrailItemStore({
    required this.note,
    required this.part,
    required this.start,
  });

  final int note;

  final String? part;
  final double start;
  double? end;
}
