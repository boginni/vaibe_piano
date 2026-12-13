import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';

class MicrophoneTunerStore extends ChangeNotifier {
  List<HeardPitchEntity> _heard = const [];
  List<HeardPitchEntity> _keys = const [];

  /// What the microphone hears, the primary first.
  List<HeardPitchEntity> get heard => _heard;

  set heard(List<HeardPitchEntity> value) {
    if (value.isEmpty && _heard.isEmpty) {
      return;
    }

    _heard = value;
    notifyListeners();
  }

  /// The notes held on a key (MIDI, the computer keyboard, the mouse).
  List<HeardPitchEntity> get keys => _keys;

  set keys(List<HeardPitchEntity> value) {
    if (value.isEmpty && _keys.isEmpty) {
      return;
    }

    _keys = value;
    notifyListeners();
  }

  /// Every note sounding, whatever the input; the first is the one shown
  /// large.
  List<HeardPitchEntity> get pitches => [..._heard, ..._keys];

  HeardPitchEntity? get pitch => _heard.firstOrNull ?? _keys.firstOrNull;
}
