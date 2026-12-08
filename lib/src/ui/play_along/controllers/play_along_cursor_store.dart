import 'package:flutter/foundation.dart';
import 'package:sheet_music/sheet_music.dart';

// Where the play-along is on the sheet. It moves every frame, so it is kept
// apart from PlayAlongStore and read by the sheet as its playhead.
class PlayAlongCursorStore extends ChangeNotifier implements ScorePlayhead {
  // The sheet lights a note once the quarters read back from `seconds`
  // reach its start; a hair past keeps float rounding from missing it.
  static const _past = 1e-6;

  TimingEntity? _timing;
  double _quarters = 0;
  double _until = 0;
  bool _playing = false;
  double _speed = 1;

  TimingEntity? get timing => _timing;

  double get quarters => _quarters;

  // Where the cursor stops to wait.
  double get until => _until;

  bool get moving => _playing && _quarters < _until;

  // While listening: each note sounding, with when it starts and ends.
  // Nothing draws it, so changing it tells no one.
  final Map<(String, int), (double, double)> heard = {};

  @override
  double get seconds {
    final timing = _timing;
    return timing == null ? 0 : timing.secondsAt(_quarters) + _past;
  }

  @override
  bool get playing => _playing;

  @override
  double get speed => _speed;

  void update({
    TimingEntity? timing,
    double? quarters,
    double? until,
    bool? playing,
    double? speed,
  }) {
    _timing = timing ?? _timing;
    _quarters = quarters ?? _quarters;
    _until = until ?? _until;
    _playing = playing ?? _playing;
    _speed = speed ?? _speed;
    notifyListeners();
  }
}
