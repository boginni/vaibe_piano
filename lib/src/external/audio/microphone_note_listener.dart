import 'dart:typed_data';

import 'package:pitch_detection/pitch_detection.dart';

import '../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../domain/dto/entities/devices/pitch_detection_method_enum.dart';
import '../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../stores/microphone_listening_store.dart';

// Turns the microphone's audio into the notes started and let go, and the
// pitches heard.
class MicrophoneNoteListener {
  const MicrophoneNoteListener(
    this.detector,
    this.severalNotesDetector, {
    required this.store,
    required this.sampleRate,
    this.windowBytes = 4096,
    this.velocity = 0.8,
    this.range = const PitchDetectionConfigEntity(
      minFrequency: 90,
      maxFrequency: 2200,
    ),
    this.pitchClassMapper = const PitchClassMapper(),
  });

  final PitchDetector detector;
  final MultiPitchDetector severalNotesDetector;
  final MicrophoneListeningStore store;
  final int sampleRate;
  final int windowBytes;
  final double velocity;
  final PitchDetectionConfigEntity range;
  final PitchClassMapper pitchClassMapper;

  int get _hopBytes => windowBytes ~/ 2;

  // Several notes need a finer spectrum: twice the window, the same hop.
  int get _severalNotesWindowBytes => windowBytes * 2;

  void start({
    required void Function(MidiEvent event) onEvent,
    required void Function(List<HeardPitchEntity> pitches) onPitch,
  }) => store
    ..onEvent = onEvent
    ..onPitch = onPitch
    ..noteTracker = PitchNoteTracker(releaseAfter: 4, holdCents: 100)
    ..severalNotesTracker = MultiPitchNoteTracker(
      releaseAfter: 4,
      holdCents: 100,
    )
    ..filter = PitchReadingFilter(config: store.filterConfig);

  void hear(Uint8List audio) {
    final noteTracker = store.noteTracker;
    final severalNotesTracker = store.severalNotesTracker;
    if (noteTracker == null || severalNotesTracker == null) {
      return;
    }
    store.unheardBytes.addAll(audio);
    final severalNotes = store.severalNotes;
    final size = severalNotes == null ? windowBytes : _severalNotesWindowBytes;
    while (store.unheardBytes.length >= size) {
      final window = Uint8List.fromList(store.unheardBytes.sublist(0, size));
      store.unheardBytes.removeRange(0, _hopBytes);
      if (severalNotes == null) {
        final frequency = store.filter.next(
          detector.detect(window, sampleRate, store.detection ?? range),
        );
        _sendChange(noteTracker.next(frequency));
        store.onPitch?.call([?_heardPitch(frequency)]);
      } else {
        final pitches = severalNotesDetector
            .detect(window, sampleRate, severalNotes)
            .pitches;
        _sendChanges(
          severalNotesTracker.next([
            for (final pitch in pitches) pitch.frequency,
          ]),
        );
        store.onPitch?.call([
          for (final pitch in pitches)
            ?_heardPitch(pitch.frequency, strength: pitch.strength),
        ]);
      }
    }
  }

  void stop() {
    _letGoOfNote();
    _letGoOfSeveralNotes();
    store.onPitch?.call(const []);
    store
      ..noteTracker = null
      ..severalNotesTracker = null
      ..onEvent = null
      ..onPitch = null
      ..unheardBytes.clear();
  }

  void useSettings(PitchSettingsEntity settings) {
    final hopSeconds = _hopBytes / 2 / sampleRate;
    store
      ..detection = range.copyWith(
        method: switch (settings.method) {
          PitchDetectionMethodEnum.autocorrelation =>
            PitchMethodEnum.autocorrelation,
          PitchDetectionMethodEnum.mcleod => PitchMethodEnum.mcleod,
        },
        minClarity: settings.minClarity,
      )
      ..filterConfig = PitchFilterConfigEntity(
        gateDecibels: settings.gateDecibels,
        gateWindows: (settings.gateSeconds / hopSeconds).round(),
        maxJumpCents: settings.maxJumpCents,
        jumpWindows: settings.jumpWindows,
        median: settings.median,
      )
      ..filter = PitchReadingFilter(config: store.filterConfig)
      ..severalNotes = settings.several
          ? MultiPitchConfigEntity(
              maxNotes: settings.maxNotes,
              minStrength: settings.minStrength,
            )
          : null;
    // What the other way of hearing still holds would be stuck.
    if (settings.several) {
      _letGoOfNote();
    } else {
      _letGoOfSeveralNotes();
    }
  }

  HeardPitchEntity? _heardPitch(double? frequency, {double strength = 1}) {
    if (frequency == null || frequency <= 0) {
      return null;
    }
    final pitch = pitchClassMapper.map(frequency);
    return HeardPitchEntity(
      frequency: frequency,
      note: pitch.midiNumber,
      cents: pitch.centsOffset,
      strength: strength,
    );
  }

  void _letGoOfNote() {
    if (store.noteTracker case final tracker?) {
      _sendChange(tracker.release());
    }
  }

  void _letGoOfSeveralNotes() {
    if (store.severalNotesTracker case final tracker?) {
      _sendChanges(tracker.release());
    }
  }

  void _sendChange(NoteChangeEntity change) {
    if (change.ended case final note?) {
      store.onEvent?.call(NoteOff(note));
    }
    if (change.started case final note?) {
      store.onEvent?.call(NoteOn(note, velocity));
    }
  }

  void _sendChanges(NoteChangesEntity changes) {
    for (final note in changes.ended) {
      store.onEvent?.call(NoteOff(note));
    }
    for (final note in changes.started) {
      store.onEvent?.call(NoteOn(note, velocity));
    }
  }
}
