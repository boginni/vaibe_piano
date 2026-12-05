import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:dart_melty_soundfont/dart_melty_soundfont.dart';

import '../audio/held_note_recorder.dart';
import '../audio/wav_encoder.dart';

class SoundFontPreset {
  const SoundFontPreset({
    required this.index,
    required this.name,
    required this.bank,
    required this.patch,
  });

  // Position in the file's preset list.
  final int index;
  final String name;

  // 0 for the General MIDI sounds, variations above that, 128 on for drums.
  final int bank;

  final int patch;

  bool get isDrumKit => bank >= 128;
}

class SoundFontNote {
  const SoundFontNote(this.wav, {this.loopStart});

  // 16-bit mono.
  final Uint8List wav;

  // Frame to loop back to while the key is held; null plays it once.
  final int? loopStart;
}

// Records a SoundFont file's instruments one key at a time. Parsing the file
// takes seconds, so one worker isolate keeps the latest file parsed: keep this
// datasource a singleton.
class SoundFontDatasource {
  SoundFontDatasource();

  static const int sampleRate = 44100;

  // Playback scales from this strike strength.
  static const int _velocity = 100;

  String? _path;
  Isolate? _isolate;
  SendPort? _worker;
  List<SoundFontPreset> _presets = const [];

  // Parses the file unless it is the one already open. A file that fails to
  // parse leaves the one open before in place.
  Future<List<SoundFontPreset>> open(String path) async {
    if (path != _path || _worker == null) {
      await _open(path);
    }
    return _presets;
  }

  Future<void> _open(String path) async {
    final data = await File(path).readAsBytes();
    final bytes = TransferableTypedData.fromList([data]);

    final replies = ReceivePort();
    final errors = ReceivePort();
    final isolate = await Isolate.spawn(
      _workerMain,
      (replies.sendPort, bytes),
      onError: errors.sendPort,
      debugName: 'soundfont',
    );
    final ready = Completer<(SendPort, List<SoundFontPreset>)>();
    errors.listen((error) {
      if (!ready.isCompleted) ready.completeError(StateError('$error'));
    });
    replies.listen((message) {
      if (ready.isCompleted) {
        return;
      }
      switch (message) {
        case (final SendPort worker, final List<SoundFontPreset> presets):
          ready.complete((worker, presets));
        case final String error:
          ready.completeError(StateError(error));
      }
    });
    try {
      final (worker, presets) = await ready.future;
      _isolate?.kill();
      _isolate = isolate;
      _worker = worker;
      _presets = presets;
      _path = path;
    } catch (_) {
      isolate.kill();
      rethrow;
    } finally {
      replies.close();
      errors.close();
    }
  }

  // Keys the instrument has no sound for are null.
  Future<List<SoundFontNote?>> render(
    SoundFontPreset preset,
    int lowest,
    int highest,
  ) async {
    final worker = _worker;
    if (worker == null) {
      throw StateError('The SoundFont is not open');
    }
    final reply = ReceivePort();
    worker.send((reply.sendPort, preset, lowest, highest));
    final result = await reply.first;
    reply.close();
    if (result is String) {
      throw StateError(result);
    }
    return result as List<SoundFontNote?>;
  }

  static void _workerMain((SendPort, TransferableTypedData) args) {
    final (main, bytes) = args;
    final Synthesizer synth;
    try {
      synth = Synthesizer.loadByteData(
        bytes.materialize().asByteData(),
        // The app's own effects take over from the SoundFont's.
        SynthesizerSettings(
          sampleRate: sampleRate,
          maximumPolyphony: 16,
          enableReverbAndChorus: false,
        ),
      );
    } catch (e) {
      main.send('Could not read the SoundFont: $e');
      return;
    }

    final presets = synth.soundFont.presets;
    final requests = ReceivePort();
    main.send((
      requests.sendPort,
      [
        for (var i = 0; i < presets.length; i++)
          SoundFontPreset(
            index: i,
            name: presets[i].name.trim(),
            bank: presets[i].bankNumber,
            patch: presets[i].patchNumber,
          ),
      ],
    ));

    requests.listen((message) {
      final (SendPort reply, SoundFontPreset preset, int lowest, int highest) =
          message as (SendPort, SoundFontPreset, int, int);
      try {
        reply.send(_renderRange(synth, preset, lowest, highest));
      } catch (e) {
        reply.send('Could not render ${preset.name}: $e');
      }
    });
  }

  static List<SoundFontNote?> _renderRange(
    Synthesizer synth,
    SoundFontPreset preset,
    int lowest,
    int highest,
  ) {
    // Drum kits only play on the General MIDI percussion channel, which
    // counts its banks from 128.
    final channel = preset.isDrumKit ? Synthesizer.percussionChannel : 0;
    final bank = preset.isDrumKit ? preset.bank - 128 : preset.bank;

    final recordings = <RecordedNote?>[];
    for (var key = lowest; key <= highest; key++) {
      synth.reset();
      synth.processMidiMessage(
        channel: channel,
        command: 0xB0, // control change
        data1: 0x00, // bank select
        data2: bank,
      );
      synth.processMidiMessage(
        channel: channel,
        command: 0xC0, // program change
        data1: preset.patch,
        data2: 0,
      );
      synth.noteOn(channel: channel, key: key, velocity: _velocity);

      final height = (key - lowest) / math.max(1, highest - lowest);
      var left = Float32List(0);
      var right = Float32List(0);
      recordings.add(
        HeldNoteRecorder.record(
          (chunk) {
            if (left.length != chunk.length) {
              left = Float32List(chunk.length);
              right = Float32List(chunk.length);
            }
            synth.render(left, right);
            for (var i = 0; i < chunk.length; i++) {
              chunk[i] = (left[i] + right[i]) / 2;
            }
          },
          sampleRate: sampleRate,
          frequency: 440 * math.pow(2, (key - 69) / 12).toDouble(),
          // Low notes ring longest; keep memory in check up top.
          maxSeconds: 8 - 5 * height,
        ),
      );
    }

    // One gain for the whole instrument keeps its own balance across keys.
    var peak = 0.0;
    for (final recording in recordings) {
      if (recording == null) continue;
      for (final s in recording.samples) {
        peak = math.max(peak, s.abs());
      }
    }
    final gain = peak == 0 ? 1.0 : 0.9 / peak;
    return [
      for (final recording in recordings)
        recording == null
            ? null
            : SoundFontNote(
                encodeWav(recording.samples, gain, sampleRate),
                loopStart: recording.loopStart,
              ),
    ];
  }
}
