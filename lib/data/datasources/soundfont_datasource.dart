import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:dart_melty_soundfont/dart_melty_soundfont.dart';
import 'package:flutter/services.dart';

import '../synth/held_note_recorder.dart';
import '../synth/wav_encoder.dart';

/// An instrument of the SoundFont, as the file describes it.
class SoundFontPreset {
  const SoundFontPreset({
    required this.index,
    required this.name,
    required this.bank,
    required this.patch,
  });

  /// Position in the file's preset list.
  final int index;
  final String name;

  /// MIDI bank: 0 for the General MIDI sounds, variations above that, and
  /// 128 onwards for drum kits.
  final int bank;

  /// MIDI program number, 0 to 127.
  final int patch;

  bool get isDrumKit => bank >= 128;
}

/// One key of a rendered instrument, ready to load into the audio engine.
class SoundFontNote {
  const SoundFontNote(this.wav, {this.loopStart});

  /// 16-bit mono WAV file.
  final Uint8List wav;

  /// Sample frame to loop back to while the key is held; null when the
  /// sound plays once and stops.
  final int? loopStart;
}

/// Reads a SoundFont (.sf2) and records its instruments one key at a time.
/// The synthesis runs on a background isolate that keeps the parsed file,
/// so switching instruments does not parse it again.
class SoundFontDataSource {
  SoundFontDataSource(this.assetKey);

  static const int sampleRate = 44100;

  /// Strike strength the keys are recorded at; playback scales from there.
  static const int _velocity = 100;

  final String assetKey;

  SendPort? _worker;
  List<SoundFontPreset> _presets = const [];

  List<SoundFontPreset> get presets => _presets;

  /// Loads the file. Must complete before anything is rendered.
  Future<void> open() async {
    final data = await rootBundle.load(assetKey);
    final bytes = TransferableTypedData.fromList([Uint8List.sublistView(data)]);

    final replies = ReceivePort();
    final errors = ReceivePort();
    final isolate = await Isolate.spawn(
      _workerMain,
      (replies.sendPort, bytes),
      onError: errors.sendPort,
      debugName: 'soundfont',
    );
    final ready = Completer<void>();
    errors.listen((error) {
      if (!ready.isCompleted) ready.completeError(StateError('$error'));
    });
    replies.listen((message) {
      if (ready.isCompleted) return;
      switch (message) {
        case (SendPort worker, List<SoundFontPreset> presets):
          _worker = worker;
          _presets = presets;
          ready.complete();
        case String error:
          ready.completeError(StateError(error));
      }
    });
    try {
      await ready.future;
    } catch (_) {
      isolate.kill();
      rethrow;
    } finally {
      replies.close();
      errors.close();
    }
  }

  /// Records every key from [lowest] to [highest] of [preset], scaled so its
  /// loudest key nearly fills the range. Keys the instrument has no sound
  /// for are null.
  Future<List<SoundFontNote?>> render(
    SoundFontPreset preset,
    int lowest,
    int highest,
  ) async {
    final worker = _worker;
    if (worker == null) throw StateError('The SoundFont is not open');
    final reply = ReceivePort();
    worker.send((reply.sendPort, preset, lowest, highest));
    final result = await reply.first;
    reply.close();
    if (result is String) throw StateError(result);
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

      final height = ((key - lowest) / math.max(1, highest - lowest));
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
