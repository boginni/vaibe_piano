import 'package:sheet_music/sheet_music.dart';

class PlayAlongTraceStore {
  final sheet = ScoreTraceStore();

  /// The pitches heard while the cursor ran forward, by the note nearest
  /// each: where the cursor was and the cents off that note.
  final Map<int, List<ScoreTracePointRecord>> dots = {};

  /// What was drawn before the cursor last went back.
  final List<ScoreTraceEntity> done = [];

  double? last;

  /// The primary pitches heard lately, latest last.
  final List<double> recent = [];
}
