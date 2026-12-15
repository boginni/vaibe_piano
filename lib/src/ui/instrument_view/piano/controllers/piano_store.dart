import 'package:flutter/foundation.dart';

import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';

/// The pointers down on the keys, and, on a touch screen too narrow for 88
/// keys a finger can play, the keys shown.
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

  /// The keys shown when not all are: kept wherever the width is.
  PianoSpanEntity get span => _span;

  set span(PianoSpanEntity value) {
    if (value == _span) {
      return;
    }

    _span = value;
    notifyListeners();
  }

  bool isSpanShownAt(double width) => touchSized && width < allKeysFromWidth;

  PianoSpanEntity spanAt(double width) =>
      isSpanShownAt(width) ? _span : PianoSpanEntity.full;
}
