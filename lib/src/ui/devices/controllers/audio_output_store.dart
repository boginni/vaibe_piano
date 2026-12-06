import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/audio_output_entity.dart';

class AudioOutputStore extends ChangeNotifier {
  bool _listed = false;
  List<AudioOutputEntity> _outputs = const [];
  AudioOutputEntity? _selected;
  Failure? _failure;

  // Whether the outputs were asked for once: until then the menu is off.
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

  // Null is the system default.
  AudioOutputEntity? get selected => _selected;

  set selected(AudioOutputEntity? value) {
    _selected = value;
    notifyListeners();
  }

  // The last problem listing or picking an output; cleared by the next try.
  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
