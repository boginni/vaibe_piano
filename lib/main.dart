import 'package:flutter/material.dart';

import 'data/datasources/alsa_seq_midi_datasource.dart';
import 'data/datasources/soloud_audio_datasource.dart';
import 'data/datasources/soundfont_datasource.dart';
import 'data/repositories/midi_input_repository_impl.dart';
import 'data/repositories/sound_repository_impl.dart';
import 'domain/usecases/get_audio_outputs.dart';
import 'domain/usecases/get_instruments.dart';
import 'domain/usecases/get_midi_devices.dart';
import 'domain/usecases/listen_to_midi_device.dart';
import 'domain/usecases/perform_midi_event.dart';
import 'domain/usecases/play_metronome_step.dart';
import 'domain/usecases/prepare_instrument.dart';
import 'domain/usecases/select_audio_output.dart';
import 'domain/usecases/select_instrument.dart';
import 'presentation/controllers/metronome_controller.dart';
import 'presentation/controllers/piano_controller.dart';
import 'presentation/pages/piano_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Composition root: the only place that knows about concrete data classes.
  final midiRepository = MidiInputRepositoryImpl(AlsaSeqMidiDataSource());
  final soundRepository = SoundRepositoryImpl(
    SoLoudAudioDataSource(),
    SoundFontDataSource('assets/fluid_r3_gm.sf2'),
  );
  final controller = PianoController(
    getMidiDevices: GetMidiDevices(midiRepository),
    listenToMidiDevice: ListenToMidiDevice(midiRepository),
    prepareInstrument: PrepareInstrument(soundRepository),
    performMidiEvent: PerformMidiEvent(soundRepository),
    getAudioOutputs: GetAudioOutputs(soundRepository),
    selectAudioOutput: SelectAudioOutput(soundRepository),
    getInstruments: GetInstruments(soundRepository),
    selectInstrument: SelectInstrument(soundRepository),
  )..start();
  final metronome = MetronomeController(
    playMetronomeStep: PlayMetronomeStep(soundRepository),
  );

  runApp(VaibePianoApp(controller: controller, metronome: metronome));
}

class VaibePianoApp extends StatelessWidget {
  const VaibePianoApp({
    super.key,
    required this.controller,
    required this.metronome,
  });

  final PianoController controller;
  final MetronomeController metronome;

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
      home: PianoPage(controller: controller, metronome: metronome),
    );
  }
}
