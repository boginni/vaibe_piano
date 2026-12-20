import 'package:flutter/foundation.dart';
import 'package:sheet_music/sheet_music.dart';

import 'records/note_span_record.dart';
import 'records/part_note_record.dart';

class PlayAlongCursorStore extends ChangeNotifier implements ScorePlayhead {
  static const _past = 1e-6;

  TimingEntity? _timing;
  double _quarters = 0;
  double _until = 0;
  bool _playing = false;
  double _speed = 1;

  TimingEntity? get timing => _timing;

  double get quarters => _quarters;

  double get until => _until;

  bool get moving => _playing && _quarters < _until;

  final Map<PartNoteRecord, NoteSpanRecord> heard = {};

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
    double? untilQuarters,
    bool? isPlaying,
    double? speed,
  }) {
    _timing = timing ?? _timing;

    _quarters = quarters ?? _quarters;

    _until = untilQuarters ?? _until;

    _playing = isPlaying ?? _playing;
    _speed = speed ?? _speed;
    notifyListeners();
  }
}
