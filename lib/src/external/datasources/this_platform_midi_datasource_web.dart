import 'midi_datasource.dart';
import 'web_midi_datasource.dart';

MidiDatasource midiDatasource() => const WebMidiDatasource();
