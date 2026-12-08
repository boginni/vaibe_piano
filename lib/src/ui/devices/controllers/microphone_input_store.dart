import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/microphone_entity.dart';

class MicrophoneInputStore extends ChangeNotifier {
  bool _listening = false;
  bool _starting = false;
  Failure? _failure;
  List<MicrophoneEntity> _microphones = const [];
  MicrophoneEntity? _selected;

  List<MicrophoneEntity> get microphones => _microphones;

  set microphones(List<MicrophoneEntity> value) {
    _microphones = value;
    notifyListeners();
  }

  // The system default when null.
  MicrophoneEntity? get selected => _selected;

  set selected(MicrophoneEntity? value) {
    _selected = value;
    notifyListeners();
  }

  bool get listening => _listening;

  set listening(bool value) {
    _listening = value;
    notifyListeners();
  }

  bool get starting => _starting;

  set starting(bool value) {
    _starting = value;
    notifyListeners();
  }

  // The last problem listening; cleared by the next start.
  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
