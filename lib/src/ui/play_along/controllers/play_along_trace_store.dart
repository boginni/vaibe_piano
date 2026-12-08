import 'package:sheet_music/sheet_music.dart';

class PlayAlongTraceStore {
  final sheet = ScoreTraceStore();

  final List<ScoreTraceEntity> done = [];

  final List<(double, double)> line = [];

  int? lead;
  double leadPitch = 0;

  Stopwatch silence = Stopwatch();

  final Map<int, List<(double, double)>> others = {};
}
