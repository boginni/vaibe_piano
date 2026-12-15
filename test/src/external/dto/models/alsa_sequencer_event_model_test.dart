import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/external/dto/models/alsa_sequencer_event_model.dart';
import 'package:vaibe_piano/src/external/dto/models/midi_event_model.dart';

void main() {
  MidiEvent? read(AlsaSequencerEventModel event) =>
      MidiEventModel.fromShortMessage(event.shortMessage!).event;

  test(
    "given the sequencer's notes, controllers, programs and pitch bends "
    'when they are made short messages '
    'then they read as the same MIDI, channel and all',
    () {
      final on =
          read(
                const AlsaSequencerEventModel(
                  type: 6,
                  channel: 0,
                  note: 60,
                  velocity: 127,
                ),
              )!
              as NoteOnEvent;
      final bank =
          read(
                const AlsaSequencerEventModel(
                  type: 10,
                  channel: 2,
                  parameter: 32,
                  value: 1,
                ),
              )!
              as ControllerChangeEvent;
      final program =
          read(
                const AlsaSequencerEventModel(type: 11, channel: 2, value: 16),
              )!
              as ProgramChangeEvent;

      expect((on.note, on.velocity), (60, 1.0));
      expect(
        read(const AlsaSequencerEventModel(type: 7, channel: 0, note: 60)),
        isA<NoteOffEvent>(),
      );
      expect((bank.number, bank.value, bank.channel), (32, 1, 2));
      expect((program.program, program.channel), (16, 2));
      expect(
        (read(
                  const AlsaSequencerEventModel(
                    type: 13,
                    channel: 0,
                    value: 8191,
                  ),
                )!
                as PitchBendEvent)
            .amount,
        1.0,
      );
      expect(
        (read(
                  const AlsaSequencerEventModel(
                    type: 13,
                    channel: 0,
                    value: -8192,
                  ),
                )!
                as PitchBendEvent)
            .amount,
        -1.0,
      );
    },
  );

  test(
    "given the announce port's events and others no MIDI message is "
    'when they are read '
    'then only a port come or gone is a device change, and none is a message',
    () {
      const portStart = AlsaSequencerEventModel(type: 63, channel: 0);
      const portExit = AlsaSequencerEventModel(type: 64, channel: 0);
      const clientStart = AlsaSequencerEventModel(type: 60, channel: 0);

      expect(portStart.isDeviceChange, isTrue);
      expect(portExit.isDeviceChange, isTrue);
      expect(clientStart.isDeviceChange, isFalse);
      expect(portStart.shortMessage, isNull);
      expect(
        const AlsaSequencerEventModel(type: 12, channel: 0).shortMessage,
        isNull,
      );
    },
  );
}
