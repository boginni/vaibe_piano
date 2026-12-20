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

  set listed(bool isListed) {
    _listed = isListed;
    notifyListeners();
  }

  List<AudioOutputEntity> get outputs => _outputs;

  set outputs(List<AudioOutputEntity> newOutputs) {
    _outputs = newOutputs;
    notifyListeners();
  }

  AudioOutputsEntity get chosen => _chosen;

  set chosen(AudioOutputsEntity newChosen) {
    _chosen = newChosen;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? newFailure) {
    _failure = newFailure;
    notifyListeners();
  }
}
