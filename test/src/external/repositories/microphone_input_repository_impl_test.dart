import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pitch_detection/pitch_detection.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaibe_piano/src/external/audio/microphone_note_listener.dart';
import 'package:vaibe_piano/src/external/stores/microphone_listening_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/heard_pitch_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_settings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/external/datasources/microphone_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/pitch_settings_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/microphone_input_repository_impl.dart';

void main() {
  late StreamController<Uint8List> audio;
  late MicrophoneInputRepositoryImpl repository;
  late List<String> events;
  late List<List<HeardPitchEntity>> heard;

  setUp(() {
    audio = StreamController<Uint8List>();
    final microphone = _FakeMicrophone(audio.stream);
    final store = MicrophoneListeningStore();
    repository = MicrophoneInputRepositoryImpl(
      microphone,
      MicrophoneNoteListener(
        const PitchDetector(),
        const MultiPitchDetector(),
        store: store,
        sampleRate: microphone.sampleRate,
      ),
      _FakePitchSettings(),
      store: store,
    );
    events = [];
    heard = [];
  });

  Future<void> listen() async {
    final notes = repository.watchNotes().listen(
      (event) => events.add(switch (event) {
        NoteOnEvent(:final note) => '+$note',
        NoteOffEvent(:final note) => '-$note',
        _ => '$event',
      }),
    );
    final pitches = repository.watchPitches().listen(
      (pitchesResult) => heard.add(pitchesResult.success),
    );

    addTearDown(notes.cancel);
    addTearDown(pitches.cancel);
    await repository.startListening();
  }

  // Enough sound for several windows of each size.
  Future<void> play(List<int> notes) async {
    audio.add(_chord(notes, 44100 ~/ 4));
    await pumpEventQueue();
  }

  test('given several notes heard at once '
      'when a double stop sounds '
      'then both notes start, and stop when it stops', () async {
    await repository.usePitchSettings(const PitchSettingsEntity(maxNotes: 2));
    await listen();

    await play([62, 69]);
    expect(events, unorderedEquals(['+62', '+69']));
    expect(heard.last.map((p) => p.note), unorderedEquals([62, 69]));

    await repository.stopListening();
    expect(events.skip(2), unorderedEquals(['-62', '-69']));
  });

  test('given one note at a time '
      'when a single note sounds '
      'then it starts, as before', () async {
    await repository.usePitchSettings(const PitchSettingsEntity());
    await listen();

    await play([69]);
    expect(events, ['+69']);
    expect(heard.last.single.note, 69);

    await repository.stopListening();
  });

  test('given several notes heard '
      'when switched to one at a time while they sound '
      'then each lets go, none stuck', () async {
    await repository.usePitchSettings(const PitchSettingsEntity(maxNotes: 2));
    await listen();
    await play([62, 69]);

    await repository.usePitchSettings(const PitchSettingsEntity());
    expect(events.skip(2), unorderedEquals(['-62', '-69']));

    await repository.stopListening();
  });
}

Uint8List _chord(List<int> notes, int samples) {
  const partials = [0.4, 0.4, 0.3, 0.2, 0.15, 0.1];
  final bytes = ByteData(samples * 2);
  for (var i = 0; i < samples; i++) {
    var value = 0.0;
    for (final note in notes) {
      final frequency = 440 * pow(2, (note - 69) / 12);
      for (final (h, amplitude) in partials.indexed) {
        value +=
            amplitude /
            notes.length *
            sin(2 * pi * frequency * (h + 1) * i / 44100 + note * h);
      }
    }
    bytes.setInt16(
      i * 2,
      (value.clamp(-1.0, 1.0) * 32767).round(),
      Endian.little,
    );
  }
  return bytes.buffer.asUint8List();
}

class _FakeMicrophone implements MicrophoneDatasource {
  _FakeMicrophone(this.stream);

  final Stream<Uint8List> stream;

  @override
  int get sampleRate => 44100;

  @override
  Future<List<InputDevice>> list() async => const [];

  @override
  Future<bool> hasPermission() async => true;

  @override
  Future<Stream<Uint8List>> start({String? id, String? label}) async => stream;

  @override
  Future<void> stop() async {}
}

class _FakePitchSettings implements PitchSettingsDatasource {
  @override
  SharedPreferencesAsync get preferences => throw UnimplementedError();

  @override
  Future<Map<String, dynamic>?> read() async => null;

  @override
  Future<void> write(Map<String, dynamic> json) async {}
}
