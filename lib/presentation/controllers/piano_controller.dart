import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/entities/audio_output.dart';
import '../../domain/entities/instrument.dart';
import '../../domain/entities/midi_device.dart';
import '../../domain/entities/midi_event.dart';
import '../../domain/entities/piano_control.dart';
import '../../domain/entities/piano_range.dart';
import '../../domain/usecases/get_audio_outputs.dart';
import '../../domain/usecases/get_instruments.dart';
import '../../domain/usecases/get_midi_devices.dart';
import '../../domain/usecases/listen_to_midi_device.dart';
import '../../domain/usecases/perform_midi_event.dart';
import '../../domain/usecases/prepare_instrument.dart';
import '../../domain/usecases/select_audio_output.dart';
import '../../domain/usecases/select_instrument.dart';

enum InstrumentStatus { loading, ready, failed }

class PianoController extends ChangeNotifier {
  PianoController({
    required this._getMidiDevices,
    required this._listenToMidiDevice,
    required this._prepareInstrument,
    required this._performMidiEvent,
    required this._getAudioOutputs,
    required this._selectAudioOutput,
    required this._getInstruments,
    required this._selectInstrument,
  });

  static const _deviceScanInterval = Duration(seconds: 2);
  static const double _pointerVelocity = 0.75;

  final GetMidiDevices _getMidiDevices;
  final ListenToMidiDevice _listenToMidiDevice;
  final PrepareInstrument _prepareInstrument;
  final PerformMidiEvent _performMidiEvent;
  final GetAudioOutputs _getAudioOutputs;
  final SelectAudioOutput _selectAudioOutput;
  final GetInstruments _getInstruments;
  final SelectInstrument _selectInstrument;

  StreamSubscription<MidiEvent>? _midiSubscription;
  Timer? _scanTimer;
  bool _autoConnect = true;

  InstrumentStatus status = InstrumentStatus.loading;
  String? error;
  List<MidiDevice> devices = const [];
  MidiDevice? connectedDevice;
  List<AudioOutput> outputs = const [];

  /// Where the sound goes; null follows the system default.
  AudioOutput? selectedOutput;
  List<Instrument> instruments = const [];

  /// What the keys play, or are about to once [switchingInstrument] ends.
  Instrument? instrument;
  bool switchingInstrument = false;
  bool pedalDown = false;
  final Set<int> pressedNotes = {};
  final Map<PianoControl, double> controls = {
    for (final control in PianoControl.values) control: control.initial,
  };
  double pitchBend = 0;

  Future<void> start() async {
    try {
      await _prepareInstrument();
      instruments = _getInstruments();
      instrument = instruments.first;
      await _selectInstrument(instrument!);
      status = InstrumentStatus.ready;
    } catch (e) {
      status = InstrumentStatus.failed;
      error = 'Could not start audio: $e';
    }
    notifyListeners();
    refreshOutputs();

    await refreshDevices();
    _scanTimer = Timer.periodic(_deviceScanInterval, (_) => refreshDevices());
  }

  Future<void> refreshDevices() async {
    final found = await _getMidiDevices();
    if (!listEquals(found, devices)) {
      devices = found;
      notifyListeners();
    }
    // An unplugged device does not end its stream, it just leaves the list.
    if (connectedDevice != null && !found.contains(connectedDevice)) {
      _stopListening();
      notifyListeners();
    }
    if (connectedDevice == null && _autoConnect && found.isNotEmpty) {
      connect(found.first);
    }
  }

  /// Looks up the audio outputs again. Done on demand rather than on a
  /// timer because asking the sound system can briefly stall playback.
  void refreshOutputs() {
    if (status != InstrumentStatus.ready) return;
    try {
      outputs = _getAudioOutputs();
    } catch (e) {
      error = 'Could not list audio outputs: $e';
    }
    notifyListeners();
  }

  Future<void> selectOutput(AudioOutput? output) async {
    final previous = selectedOutput;
    selectedOutput = output;
    error = null;
    notifyListeners();
    try {
      await _selectAudioOutput(output);
    } catch (e) {
      // A failed switch leaves the engine with no device at all, so go back
      // to the one that worked.
      selectedOutput = previous;
      error = 'Could not use ${output?.name ?? 'the system default'}: $e';
      try {
        await _selectAudioOutput(previous);
      } catch (_) {
        selectedOutput = null;
      }
      notifyListeners();
    }
  }

  Future<void> selectInstrument(Instrument choice) async {
    if (status != InstrumentStatus.ready || choice == instrument) return;
    final previous = instrument;
    instrument = choice;
    switchingInstrument = true;
    error = null;
    notifyListeners();
    try {
      await _selectInstrument(choice);
    } catch (e) {
      if (instrument == choice) {
        instrument = previous;
        error = 'Could not load ${choice.name}: $e';
      }
    }
    // A later pick is still loading; it clears the flag when done.
    if (instrument == choice || instrument == previous) {
      switchingInstrument = false;
    }
    notifyListeners();
  }

  void connect(MidiDevice device) {
    _stopListening();
    _autoConnect = true;
    error = null;
    connectedDevice = device;
    _midiSubscription = _listenToMidiDevice(device).listen(
      _handle,
      onError: (Object e) {
        // Don't retry in a loop against a port that refuses to open.
        _autoConnect = false;
        error = 'Could not read ${device.name}: $e';
      },
      onDone: () {
        _stopListening();
        notifyListeners();
      },
    );
    notifyListeners();
  }

  void disconnect() {
    _autoConnect = false;
    _stopListening();
    notifyListeners();
  }

  void pressKey(int note) => _handle(NoteOn(note, _pointerVelocity));

  void releaseKey(int note) => _handle(NoteOff(note));

  void setPedal({required bool pressed}) {
    if (pressed != pedalDown) _handle(SustainPedal(pressed: pressed));
  }

  void setControl(PianoControl control, double value) =>
      _handle(ControlChange(control, value));

  void setPitchBend(double amount) => _handle(PitchBend(amount));

  void _handle(MidiEvent event) {
    if (status != InstrumentStatus.ready) return;
    _performMidiEvent(event);
    switch (event) {
      case NoteOn(:final note):
        if (PianoRange.contains(note)) pressedNotes.add(note);
      case NoteOff(:final note):
        pressedNotes.remove(note);
      case SustainPedal(:final pressed):
        pedalDown = pressed;
      case ControlChange(:final control, :final value):
        controls[control] = value;
      case PitchBend(:final amount):
        pitchBend = amount;
    }
    notifyListeners();
  }

  void _stopListening() {
    _midiSubscription?.cancel();
    _midiSubscription = null;
    connectedDevice = null;
    // Keys held on a device that vanished would otherwise ring forever.
    for (final note in pressedNotes.toList()) {
      _handle(NoteOff(note));
    }
    if (pedalDown) _handle(const SustainPedal(pressed: false));
    if (pitchBend != 0) _handle(const PitchBend(0));
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _midiSubscription?.cancel();
    super.dispose();
  }
}
