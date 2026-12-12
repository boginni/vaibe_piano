import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../domain/failures/midi_input_failure.dart';
import '../../domain/repositories/midi_input_repository.dart';
import '../datasources/midi_datasource.dart';

class MidiInputRepositoryImpl implements MidiInputRepository {
  MidiInputRepositoryImpl(
    this.datasource, {
    this.scanInterval = const Duration(seconds: 2),
    this.settleTime = const Duration(milliseconds: 300),
  });

  final MidiDatasource datasource;
  final Duration scanInterval;

  // A device plugged in announces itself several times over a moment.
  final Duration settleTime;

  StreamSubscription<void>? _changes;
  Timer? _settle;

  void Function(MidiInputStatusEntity status)? _onStatus;
  void Function(MidiEvent event)? _onEvent;
  void Function(Failure failure)? _onFailure;

  Timer? _scan;
  StreamSubscription<MidiEvent>? _subscription;
  List<MidiDeviceEntity> _devices = const [];
  MidiDeviceEntity? _connected;
  bool _autoConnect = true;
  bool _listingFailed = false;

  @override
  void watch({
    required void Function(MidiInputStatusEntity status) onStatus,
    required void Function(MidiEvent event) onEvent,
    required void Function(Failure failure) onFailure,
  }) {
    stopWatching();
    _onStatus = onStatus;
    _onEvent = onEvent;
    _onFailure = onFailure;
    unawaited(_scanDevices());
    final changes = datasource.deviceChanges();
    if (changes == null) {
      _poll();
      return;
    }
    _changes = changes.listen(
      (_) {
        _settle?.cancel();
        _settle = Timer(settleTime, _scanDevices);
      },
      onError: (Object _) => _poll(),
      onDone: _poll,
      cancelOnError: true,
    );
  }

  void _poll() {
    _changes = null;
    if (_onStatus == null) {
      return;
    }
    _scan ??= Timer.periodic(scanInterval, (_) => _scanDevices());
  }

  @override
  void connect(MidiDeviceEntity device) {
    _close();
    _autoConnect = true;
    _connected = device;
    _subscription = datasource
        .events(device.id)
        .listen(
          (event) => _onEvent?.call(event),
          onError: (Object e, StackTrace s) {
            _autoConnect = false;
            _close();
            _emit();
            _onFailure?.call(MidiDeviceFailure(device, e, s));
          },
          onDone: () {
            _close();
            _emit();
          },
          cancelOnError: true,
        );
    _emit();
  }

  @override
  void disconnect() {
    _autoConnect = false;
    _close();
    _emit();
  }

  @override
  void stopWatching() {
    _scan?.cancel();
    _scan = null;
    _settle?.cancel();
    _settle = null;
    unawaited(_changes?.cancel());
    _changes = null;
    _close();
    _onStatus = null;
    _onEvent = null;
    _onFailure = null;
  }

  Future<void> _scanDevices() async {
    List<MidiDeviceEntity> found;
    Failure? failure;
    try {
      found = await datasource.listDevices();
      _listingFailed = false;
    } catch (e, s) {
      found = const [];
      if (!_listingFailed) {
        _listingFailed = true;
        failure = MidiDevicesUnavailableFailure(e, s);
      }
    }
    if (_onStatus == null) {
      return;
    }
    var changed = !listEquals(found, _devices);
    _devices = found;
    final connected = _connected;
    if (connected != null && !found.contains(connected)) {
      _close();
      changed = true;
    }
    if (_connected == null && _autoConnect && found.isNotEmpty) {
      connect(found.first);
    } else if (changed) {
      _emit();
    }
    if (failure != null) {
      _onFailure?.call(failure);
    }
  }

  void _close() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    _connected = null;
  }

  void _emit() {
    _onStatus?.call(
      MidiInputStatusEntity(devices: _devices, connected: _connected),
    );
  }
}
