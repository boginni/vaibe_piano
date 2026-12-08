import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/audio_output_entity.dart';

class AudioOutputStore extends ChangeNotifier {
  bool _listed = false;
  List<AudioOutputEntity> _outputs = const [];
  AudioOutputEntity? _selected;
  Failure? _failure;

  bool get listed => _listed;

  set listed(bool value) {
    _listed = value;
    notifyListeners();
  }

  List<AudioOutputEntity> get outputs => _outputs;

  set outputs(List<AudioOutputEntity> value) {
    _outputs = value;
    notifyListeners();
  }

  AudioOutputEntity? get selected => _selected;

  set selected(AudioOutputEntity? value) {
    _selected = value;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
