import 'package:sheet_music/sheet_music.dart';

class PlayAlongTraceStore {
  final sheet = ScoreTraceStore();

  final Map<int, List<ScoreTracePointRecord>> dots = {};

  final List<ScoreTraceEntity> done = [];

  double? last;

  final List<double> recent = [];
}
