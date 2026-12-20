import 'package:flutter/foundation.dart';

import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';

class PianoStore extends ChangeNotifier {
  PianoStore({
    this.touchSized = false,
    this.allKeysFromWidth = 1100,
    this.spanWhites = 15,
  });

  final bool touchSized;
  final double allKeysFromWidth;
  final int spanWhites;

  final Map<int, int> pointerNotes = {};

  late PianoSpanEntity _span = PianoSpanEntity.around(
    PianoSpanEntity.middleC,
    whites: spanWhites,
  );

  PianoSpanEntity get span => _span;

  set span(PianoSpanEntity newSpan) {
    if (newSpan == _span) {
      return;
    }

    _span = newSpan;
    notifyListeners();
  }

  bool isSpanShownAt(double width) => touchSized && width < allKeysFromWidth;

  PianoSpanEntity spanAt(double width) =>
      isSpanShownAt(width) ? _span : PianoSpanEntity.full;
}
