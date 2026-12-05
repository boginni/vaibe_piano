import 'dart:io';

import '../../domain/dto/entities/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import 'alsa_midi_datasource.dart';
import 'core_midi_datasource.dart';
import 'win_mm_midi_datasource.dart';

// MIDI input of one platform's system.
abstract interface class MidiDatasource {
  // The ALSA sequencer on Linux, WinMM on Windows, CoreMIDI on macOS.
  factory MidiDatasource.forThisPlatform() => Platform.isWindows
      ? WinMmMidiDatasource()
      : Platform.isMacOS
      ? const CoreMidiDatasource()
      : const AlsaMidiDatasource();

  Future<List<MidiDeviceEntity>> listDevices();

  // Errors if the device cannot be opened; cancelling closes it.
  Stream<MidiEvent> events(String deviceId);
}
