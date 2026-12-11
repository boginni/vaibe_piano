import 'package:flutter/foundation.dart';
import 'package:sheet_music/sheet_music.dart';

// Where the blank sheet is written, moving every frame while it runs.
class BlankSheetCursorStore extends ChangeNotifier implements ScorePlayhead {
  static const _past = 1e-6;

  double _bpm = 120;
  double _quarters = 0;
  bool _playing = false;

  double get quarters => _quarters;

  @override
  double get seconds => _quarters * 60 / _bpm + _past;

  @override
  bool get playing => _playing;

  @override
  double get speed => 1;

  void update({double? bpm, double? quarters, bool? playing}) {
    _bpm = bpm ?? _bpm;
    _quarters = quarters ?? _quarters;
    _playing = playing ?? _playing;
    notifyListeners();
  }
}
