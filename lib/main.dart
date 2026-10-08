import 'package:flutter/material.dart';

import 'data/datasources/alsa_raw_midi_datasource.dart';
import 'data/datasources/soloud_audio_datasource.dart';
import 'data/repositories/midi_input_repository_impl.dart';
import 'data/repositories/sound_repository_impl.dart';
import 'domain/usecases/get_midi_devices.dart';
import 'domain/usecases/listen_to_midi_device.dart';
import 'domain/usecases/perform_midi_event.dart';
import 'domain/usecases/prepare_instrument.dart';
import 'presentation/controllers/piano_controller.dart';
import 'presentation/pages/piano_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition root: the only place that knows about concrete data classes.
  final midiRepository = MidiInputRepositoryImpl(AlsaRawMidiDataSource());
  final soundRepository = SoundRepositoryImpl(SoLoudAudioDataSource());
  final controller = PianoController(
    getMidiDevices: GetMidiDevices(midiRepository),
    listenToMidiDevice: ListenToMidiDevice(midiRepository),
    prepareInstrument: PrepareInstrument(soundRepository),
    performMidiEvent: PerformMidiEvent(soundRepository),
  )..start();

  runApp(VaibePianoApp(controller: controller));
}

class VaibePianoApp extends StatelessWidget {
  const VaibePianoApp({super.key, required this.controller});

  final PianoController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vaibe Piano',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
      ),
      home: PianoPage(controller: controller),
    );
  }
}
