import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/heard_pitch_entity.dart';

// What the microphone hears, many times a second: apart from
// MicrophoneInputStore, so only the tuner redraws.
class MicrophoneTunerStore extends ChangeNotifier {
  HeardPitchEntity? _pitch;

  HeardPitchEntity? get pitch => _pitch;

  set pitch(HeardPitchEntity? value) {
    if (value == null && _pitch == null) {
      return;
    }
    _pitch = value;
    notifyListeners();
  }
}
