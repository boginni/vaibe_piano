import 'dart:async';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../stores/midi_device_scan_store.dart';
import 'midi_datasource.dart';

/// Says which MIDI devices there are: at once, then each time the system says
/// one came or went, or every scanInterval where it can't.
class MidiDeviceScanDatasource {
  const MidiDeviceScanDatasource(
    this.midi, {
    required this.store,
    this.scanInterval = const Duration(seconds: 2),
    this.settleTime = const Duration(milliseconds: 300),
  });

  final MidiDatasource midi;
  final MidiDeviceScanStore store;
  final Duration scanInterval;

  /// A device plugged in announces itself several times over a moment.
  final Duration settleTime;

  void start({
    required void Function(List<MidiDeviceEntity> devices) onDevices,
    required void Function(Object error, StackTrace stackTrace) onError,
  }) {
    stop();
    store
      ..onDevices = onDevices
      ..onError = onError;

    unawaited(_scanDevices());

    final changes = midi.deviceChanges();

    if (changes == null) {
      _startPolling();

      return;
    }

    store.changes = changes.listen(
      (_) {
        store.waitToSettle?.cancel();
        store.waitToSettle = Timer(settleTime, _scanDevices);
      },
      onError: (Object _) => _startPolling(),
      onDone: _startPolling,
      cancelOnError: true,
    );
  }

  void stop() {
    store.polling?.cancel();
    store.waitToSettle?.cancel();
    unawaited(store.changes?.cancel());
    store
      ..polling = null
      ..waitToSettle = null
      ..changes = null
      ..onDevices = null
      ..onError = null;
  }

  void _startPolling() {
    store.changes = null;

    if (store.onDevices == null) {
      return;
    }

    store.polling ??= Timer.periodic(scanInterval, (_) => _scanDevices());
  }

  /// An error is told once, not at every scan that meets it again.
  Future<void> _scanDevices() async {
    final List<MidiDeviceEntity> devices;

    try {
      devices = await midi.listDevices();
    } catch (e, s) {
      final isNewError = !store.didLastScanFail;

      store.didLastScanFail = true;

      store.onDevices?.call(const []);

      if (isNewError) {
        store.onError?.call(e, s);
      }

      return;
    }

    store.didLastScanFail = false;
    store.onDevices?.call(devices);
  }
}
