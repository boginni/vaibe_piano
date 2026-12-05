import 'package:flutter/foundation.dart';

enum PianoPanel { metronome, controls }

// Which panel is open under the top bar; null for none.
class PianoViewStore extends ChangeNotifier
    implements ValueListenable<PianoPanel?> {
  PianoPanel? _panel;

  PianoPanel? get panel => _panel;

  set panel(PianoPanel? value) {
    _panel = value;
    notifyListeners();
  }

  @override
  PianoPanel? get value => _panel;
}
