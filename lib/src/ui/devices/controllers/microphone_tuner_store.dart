import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';

class MicrophoneTunerStore extends ChangeNotifier {
  List<HeardPitchEntity> _heard = const [];
  List<HeardPitchEntity> _keys = const [];

  List<HeardPitchEntity> get heard => _heard;

  set heard(List<HeardPitchEntity> newHeard) {
    if (newHeard.isEmpty && _heard.isEmpty) {
      return;
    }

    _heard = newHeard;
    notifyListeners();
  }

  List<HeardPitchEntity> get keys => _keys;

  set keys(List<HeardPitchEntity> newKeys) {
    if (newKeys.isEmpty && _keys.isEmpty) {
      return;
    }

    _keys = newKeys;
    notifyListeners();
  }

  List<HeardPitchEntity> get pitches => [..._heard, ..._keys];

  HeardPitchEntity? get pitch => _heard.firstOrNull ?? _keys.firstOrNull;
}
