import 'dart:io';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import 'alsa_midi_datasource.dart';
import 'core_midi_datasource.dart';
import 'win_mm_midi_datasource.dart';

abstract interface class MidiDatasource {
  static MidiDatasource forThisPlatform() => Platform.isWindows
      ? WinMmMidiDatasource()
      : Platform.isMacOS
      ? const CoreMidiDatasource()
      : const AlsaMidiDatasource();

  Future<List<MidiDeviceEntity>> listDevices();

  Stream<MidiEvent> events(String deviceId);
}
