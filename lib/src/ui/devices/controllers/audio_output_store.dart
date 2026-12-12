import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/audio_outputs_entity.dart';

class AudioOutputStore extends ChangeNotifier {
  bool _listed = false;
  List<AudioOutputEntity> _outputs = const [];
  AudioOutputsEntity _chosen = const AudioOutputsEntity();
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

  AudioOutputsEntity get chosen => _chosen;

  set chosen(AudioOutputsEntity value) {
    _chosen = value;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
