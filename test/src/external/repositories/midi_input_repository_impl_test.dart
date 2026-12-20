import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/datasources/midi_device_scan_datasource.dart';
import 'package:vaibe_piano/src/external/stores/midi_connection_store.dart';
import 'package:vaibe_piano/src/external/stores/midi_device_scan_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/midi_device_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/midi_input_status_entity.dart';
import 'package:vaibe_piano/src/domain/failures/midi_input_failure.dart';
import 'package:vaibe_piano/src/external/datasources/midi_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/midi_input_repository_impl.dart';

class _FakeAlsa implements MidiDatasource {
  List<MidiDeviceEntity> devices = [];
  final Map<String, StreamController<MidiEvent>> ports = {};

  @override
  Future<List<MidiDeviceEntity>> listDevices() async => devices;

  @override
  Stream<MidiEvent> events(String deviceId) =>
      (ports[deviceId] = StreamController<MidiEvent>()).stream;

  StreamController<void>? changes;

  @override
  Stream<void>? deviceChanges() => changes?.stream;
}

void main() {
  const casio = MidiDeviceEntity(id: '40:0', name: 'CASIO');
  const korg = MidiDeviceEntity(id: '41:0', name: 'KORG');
  const scan = Duration(milliseconds: 5);

  late _FakeAlsa alsa;
  late MidiInputRepositoryImpl repository;
  late List<MidiInputStatusEntity> statuses;
  late List<MidiEvent> events;
  late List<Failure> failures;

  Future<void> nextScan() => Future<void>.delayed(scan * 3);

  setUp(() {
    alsa = _FakeAlsa();
    repository = MidiInputRepositoryImpl(
      alsa,
      MidiDeviceScanDatasource(
        alsa,
        store: MidiDeviceScanStore(),
        scanInterval: scan,
      ),
      store: MidiConnectionStore(),
    );
    statuses = [];
    events = [];
    failures = [];
  });

  final watching = <StreamSubscription<Object>>[];

  tearDown(() async {
    for (final subscription in watching) {
      await subscription.cancel();
    }

    watching.clear();
  });

  void watch() => watching
    ..add(repository.watchEvents().listen(events.add))
    ..add(
      repository.watchStatus().listen((statusResult) {
        if (statusResult.isFailure) {
          failures.add(statusResult.failure);
        } else {
          statuses.add(statusResult.success);
        }
      }),
    );

  test('given a keyboard plugged in '
      'when the devices are scanned '
      'then it connects by itself and its events come through', () async {
    alsa.devices = [casio];
    watch();
    await nextScan();

    expect(statuses.last.connected, casio);
    alsa.ports[casio.id]!.add(const NoteOnEvent(60, 1));
    await nextScan();
    expect(events, hasLength(1));
  });

  test('given a connected keyboard '
      'when it is unplugged '
      'then it is no longer connected', () async {
    alsa.devices = [casio];
    watch();
    await nextScan();

    alsa.devices = [];
    await nextScan();

    expect(statuses.last.connected, isNull);
    expect(alsa.ports[casio.id]!.hasListener, isFalse);
  });

  test('given the player disconnected '
      'when the devices are scanned again '
      'then it stays disconnected until they pick one', () async {
    alsa.devices = [casio, korg];
    watch();
    await nextScan();

    await repository.disconnect();
    await nextScan();
    expect(statuses.last.connected, isNull);

    await repository.connect(korg);
    await pumpEventQueue();
    expect(statuses.last.connected, korg);
  });

  test('given a port that refuses to open '
      'when it fails '
      'then the failure is reported and it is not retried', () async {
    alsa.devices = [casio];
    watch();
    await nextScan();

    alsa.ports[casio.id]!.addError(StateError('busy'));
    await nextScan();

    expect(failures.single, isA<MidiDeviceFailure>());
    expect(statuses.last.connected, isNull);
    expect(alsa.ports, hasLength(1));
  });

  group('given the system says when devices come and go', () {
    setUp(() {
      alsa.changes = StreamController<void>();
      repository = MidiInputRepositoryImpl(
        alsa,
        MidiDeviceScanDatasource(
          alsa,
          store: MidiDeviceScanStore(),
          scanInterval: scan,
          settleTime: scan,
        ),
        store: MidiConnectionStore(),
      );
    });

    test('when a keyboard is plugged in without a word '
        'then nothing is polled, so it is not found', () async {
      watch();
      await nextScan();

      alsa.devices = [casio];
      await nextScan();

      expect(statuses.lastOrNull?.connected, isNull);
    });

    test('when a keyboard announces itself '
        'then it is found and connected', () async {
      watch();
      await nextScan();

      alsa.devices = [casio];
      alsa.changes!.add(null);
      await nextScan();

      expect(statuses.last.connected, casio);
    });

    test('when the announcements stop '
        'then devices are polled again', () async {
      watch();
      await nextScan();

      await alsa.changes!.close();
      alsa.devices = [casio];
      await nextScan();

      expect(statuses.last.connected, casio);
    });
  });
}
