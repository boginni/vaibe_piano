import 'dart:async';
import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:pitch_detection/pitch_detection.dart';

import '../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../domain/dto/entities/midi_event.dart';

class MicrophoneListeningStore {
  StreamSubscription<Uint8List>? subscription;
  final notes = StreamController<MidiEvent>.broadcast(sync: true);
  final pitches = StreamController<Result<List<HeardPitchEntity>>>.broadcast(
    sync: true,
  );
  void Function(MidiEvent event)? onEvent;
  void Function(List<HeardPitchEntity> pitches)? onPitch;

  PitchDetectionConfigEntity? detection;
  PitchFilterConfigEntity filterConfig = const PitchFilterConfigEntity();
  PitchReadingFilter filter = PitchReadingFilter();

  MultiPitchConfigEntity? severalNotes;

  PitchNoteTracker? noteTracker;
  MultiPitchNoteTracker? severalNotesTracker;
  final List<int> unheardBytes = [];
}
