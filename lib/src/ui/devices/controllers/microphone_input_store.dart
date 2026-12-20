import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/microphone_entity.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';

class MicrophoneInputStore extends ChangeNotifier {
  bool _listening = false;
  StreamSubscription<MidiEvent>? notes;
  StreamSubscription<Result<List<HeardPitchEntity>>>? pitches;
  bool _starting = false;
  Failure? _failure;
  List<MicrophoneEntity> _microphones = const [];
  MicrophoneEntity? _selected;
  PitchSettingsEntity _pitchSettings = const PitchSettingsEntity();
  bool _pitchSettingsOpen = false;

  PitchSettingsEntity get pitchSettings => _pitchSettings;

  set pitchSettings(PitchSettingsEntity newPitchSettings) {
    _pitchSettings = newPitchSettings;
    notifyListeners();
  }

  bool get pitchSettingsOpen => _pitchSettingsOpen;

  set pitchSettingsOpen(bool isPitchSettingsOpen) {
    _pitchSettingsOpen = isPitchSettingsOpen;
    notifyListeners();
  }

  List<MicrophoneEntity> get microphones => _microphones;

  set microphones(List<MicrophoneEntity> newMicrophones) {
    _microphones = newMicrophones;
    notifyListeners();
  }

  MicrophoneEntity? get selected => _selected;

  set selected(MicrophoneEntity? newSelected) {
    _selected = newSelected;
    notifyListeners();
  }

  bool get listening => _listening;

  set listening(bool isListening) {
    _listening = isListening;
    notifyListeners();
  }

  bool get starting => _starting;

  set starting(bool isStarting) {
    _starting = isStarting;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? newFailure) {
    _failure = newFailure;
    notifyListeners();
  }
}
