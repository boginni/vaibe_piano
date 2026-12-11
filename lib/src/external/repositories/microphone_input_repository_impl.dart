import 'dart:async';
import 'dart:typed_data';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:pitch_detection/pitch_detection.dart';

import '../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../domain/dto/entities/devices/microphone_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/devices/pitch_detection_method_enum.dart';
import '../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../domain/failures/microphone_failure.dart';
import '../../domain/repositories/microphone_input_repository.dart';
import '../datasources/microphone_datasource.dart';
import '../datasources/pitch_settings_datasource.dart';
import '../dto/models/pitch_settings_model.dart';

class MicrophoneInputRepositoryImpl implements MicrophoneInputRepository {
  MicrophoneInputRepositoryImpl(
    this.microphone,
    this.detector,
    this.multiDetector,
    this.pitchSettings,
  );

  static const _windowBytes = 4096;
  static const _hopBytes = _windowBytes ~/ 2;
  // Several notes need a finer spectrum: twice the window, the same hop.
  static const _multiWindowBytes = _windowBytes * 2;
  static const _range = PitchDetectionConfigEntity(
    minFrequency: 90,
    maxFrequency: 2200,
  );

  final MicrophoneDatasource microphone;
  final PitchDetector detector;
  final MultiPitchDetector multiDetector;
  final PitchSettingsDatasource pitchSettings;

  PitchDetectionConfigEntity _config = _range;
  PitchFilterConfigEntity _filterConfig = const PitchFilterConfigEntity();
  PitchReadingFilter _filter = PitchReadingFilter();
  MultiPitchConfigEntity? _multi;

  StreamSubscription<Uint8List>? _subscription;
  PitchNoteTracker? _notes;
  MultiPitchNoteTracker? _multiNotes;
  void Function(MidiEvent event)? _onEvent;
  void Function(List<HeardPitchEntity> pitches)? _onPitch;
  final List<int> _pending = [];

  @override
  Future<Result<List<MicrophoneEntity>>> listMicrophones() async {
    try {
      return Result.success([
        for (final device in await microphone.list())
          MicrophoneEntity(id: device.id, name: device.label),
      ]);
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Future<Result<void>> watch({
    MicrophoneEntity? device,
    required void Function(MidiEvent event) onEvent,
    required void Function(List<HeardPitchEntity> pitches) onPitch,
    required void Function(Failure failure) onFailure,
  }) async {
    await stopWatching();
    try {
      if (!await microphone.hasPermission()) {
        return Result.failure(
          MicrophoneFailure(
            'permission denied',
            StackTrace.current,
            denied: true,
          ),
        );
      }
      final stream = await microphone.start(
        id: device?.id,
        label: device?.name,
      );
      _onEvent = onEvent;
      _onPitch = onPitch;
      _notes = PitchNoteTracker(releaseAfter: 4, holdCents: 100);
      _multiNotes = MultiPitchNoteTracker(releaseAfter: 4, holdCents: 100);
      _filter = PitchReadingFilter(config: _filterConfig);
      _subscription = stream.listen(
        _feed,
        onError: (Object e, StackTrace s) {
          unawaited(stopWatching());
          onFailure(MicrophoneFailure(e, s));
        },
      );
      return const Result.success();
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  void _feed(Uint8List chunk) {
    final notes = _notes;
    final multiNotes = _multiNotes;
    final onEvent = _onEvent;
    if (notes == null || multiNotes == null || onEvent == null) {
      return;
    }
    _pending.addAll(chunk);
    final multi = _multi;
    final size = multi == null ? _windowBytes : _multiWindowBytes;
    while (_pending.length >= size) {
      final window = Uint8List.fromList(_pending.sublist(0, size));
      _pending.removeRange(0, _hopBytes);
      if (multi == null) {
        final frequency = _filter.next(
          detector.detect(window, MicrophoneDatasource.sampleRate, _config),
        );
        _send(notes.next(frequency), onEvent);
        _onPitch?.call([?_heard(frequency)]);
      } else {
        final pitches = multiDetector
            .detect(window, MicrophoneDatasource.sampleRate, multi)
            .pitches;
        _sendAll(
          multiNotes.next([for (final pitch in pitches) pitch.frequency]),
          onEvent,
        );
        _onPitch?.call([
          for (final pitch in pitches)
            ?_heard(pitch.frequency, strength: pitch.strength),
        ]);
      }
    }
  }

  static const _mapper = PitchClassMapper();

  static HeardPitchEntity? _heard(double? frequency, {double strength = 1}) {
    if (frequency == null || frequency <= 0) {
      return null;
    }
    final pitch = _mapper.map(frequency);
    return HeardPitchEntity(
      frequency: frequency,
      note: pitch.midiNumber,
      cents: pitch.centsOffset,
      strength: strength,
    );
  }

  static const _velocity = 0.8;

  static void _send(
    NoteChangeEntity change,
    void Function(MidiEvent event) onEvent,
  ) {
    if (change.ended case final note?) {
      onEvent(NoteOff(note));
    }
    if (change.started case final note?) {
      onEvent(NoteOn(note, _velocity));
    }
  }

  static void _sendAll(
    NoteChangesEntity changes,
    void Function(MidiEvent event) onEvent,
  ) {
    for (final note in changes.ended) {
      onEvent(NoteOff(note));
    }
    for (final note in changes.started) {
      onEvent(NoteOn(note, _velocity));
    }
  }

  @override
  Future<void> stopWatching() async {
    final subscription = _subscription;
    _subscription = null;
    if (subscription == null) {
      return;
    }
    await subscription.cancel();
    if ((_notes, _onEvent) case (final notes?, final onEvent?)) {
      _send(notes.release(), onEvent);
    }
    if ((_multiNotes, _onEvent) case (final notes?, final onEvent?)) {
      _sendAll(notes.release(), onEvent);
    }
    _onPitch?.call(const []);
    _notes = null;
    _multiNotes = null;
    _onEvent = null;
    _onPitch = null;
    _pending.clear();
    await microphone.stop();
  }

  @override
  void usePitchSettings(PitchSettingsEntity settings) {
    _config = _range.copyWith(
      method: switch (settings.method) {
        PitchDetectionMethodEnum.autocorrelation =>
          PitchMethodEnum.autocorrelation,
        PitchDetectionMethodEnum.mcleod => PitchMethodEnum.mcleod,
      },
      minClarity: settings.minClarity,
    );
    _filterConfig = PitchFilterConfigEntity(
      gateDecibels: settings.gateDecibels,
      gateWindows: (settings.gateSeconds / _hopSeconds).round(),
      maxJumpCents: settings.maxJumpCents,
      jumpWindows: settings.jumpWindows,
      median: settings.median,
    );
    _filter = PitchReadingFilter(config: _filterConfig);
    _multi = settings.several
        ? MultiPitchConfigEntity(
            maxNotes: settings.maxNotes,
            minStrength: settings.minStrength,
          )
        : null;
    _switchTracker();
  }

  // Lets go of what the other way of hearing still holds, so switching
  // between one note and several leaves none stuck.
  void _switchTracker() {
    final onEvent = _onEvent;
    if (onEvent == null) {
      return;
    }
    if (_multi == null) {
      if (_multiNotes case final notes?) {
        _sendAll(notes.release(), onEvent);
      }
    } else if (_notes case final notes?) {
      _send(notes.release(), onEvent);
    }
  }

  static const _hopSeconds = _hopBytes / 2 / MicrophoneDatasource.sampleRate;

  @override
  Future<Result<PitchSettingsEntity>> savedPitchSettings() async {
    try {
      final json = await pitchSettings.read();
      return Result.success(
        json == null
            ? const PitchSettingsEntity()
            : PitchSettingsModel.fromJson(json),
      );
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }

  @override
  Future<Result<void>> savePitchSettings(PitchSettingsEntity settings) async {
    try {
      await pitchSettings.write(PitchSettingsModel.toJson(settings));
      return const Result.success();
    } catch (e, s) {
      return Result.failure(MicrophoneFailure(e, s));
    }
  }
}
