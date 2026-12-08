import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';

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
