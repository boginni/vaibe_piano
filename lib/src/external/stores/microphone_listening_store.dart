import 'dart:async';
import 'dart:typed_data';

import 'package:pitch_detection/pitch_detection.dart';

import '../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../domain/dto/entities/midi_event.dart';

class MicrophoneListeningStore {
  StreamSubscription<Uint8List>? subscription;
  void Function(MidiEvent event)? onEvent;
  void Function(List<HeardPitchEntity> pitches)? onPitch;

  PitchDetectionConfigEntity? detection;
  PitchFilterConfigEntity filterConfig = const PitchFilterConfigEntity();
  PitchReadingFilter filter = PitchReadingFilter();

  /// Null while one note is heard at a time.
  MultiPitchConfigEntity? severalNotes;

  PitchNoteTracker? noteTracker;
  MultiPitchNoteTracker? severalNotesTracker;
  final List<int> unheardBytes = [];
}
