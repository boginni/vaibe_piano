import 'dart:convert';
import 'dart:typed_data';

import '../records/held_midi_file_note_record.dart';
import '../records/midi_file_content_record.dart';
import '../records/midi_file_note_record.dart';

/// A Standard MIDI File (format 0, 1 or 2) read in ticks, which the score
/// needs: the notes paired from their note-ons and note-offs per track,
/// channel and key, the first struck let go first.
class MidiFileReaderModel {
  const MidiFileReaderModel(this.bytes);

  final Uint8List bytes;

  /// 120 bpm, 4/4 and C major: what the MIDI standard assumes without them.
  static const _defaultMicrosecondsPerQuarter = 500000;

  MidiFileContentRecord get content {
    final byteView = ByteData.sublistView(bytes);

    final isMidiFile =
        bytes.length >= 14 && ascii.decode(bytes.sublist(0, 4)) == 'MThd';

    if (isMidiFile == false) {
      throw const FormatException('Not a MIDI file');
    }

    final headerLength = byteView.getUint32(4);
    final trackCount = byteView.getUint16(10);
    final division = byteView.getUint16(12);

    if (division & 0x8000 != 0) {
      throw const FormatException(
        'MIDI files timed in SMPTE frames are not read',
      );
    }

    int? microsecondsPerQuarter;
    int? beats;
    int? beatType;
    int? fifths;

    final trackNames = <String>[];
    final notes = <MidiFileNoteRecord>[];

    var offset = 8 + headerLength;

    for (
      var track = 0;
      track < trackCount && offset + 8 <= bytes.length;
      track++
    ) {
      final chunkType = ascii.decode(bytes.sublist(offset, offset + 4));
      final chunkLength = byteView.getUint32(offset + 4);
      final chunkEnd = (offset + 8 + chunkLength).clamp(0, bytes.length);

      if (chunkType != 'MTrk') {
        offset = chunkEnd;
        track--;
        continue;
      }

      final programs = List.filled(16, 0);
      final held = <int, List<HeldMidiFileNoteRecord>>{};

      var position = offset + 8;
      var tick = 0;
      var runningStatus = 0;
      String? trackName;

      int readVariableLength() {
        var quantity = 0;

        while (position < chunkEnd) {
          final byte = bytes[position++];

          quantity = (quantity << 7) | (byte & 0x7F);

          if (byte & 0x80 == 0) {
            break;
          }
        }

        return quantity;
      }

      void endNote(int channel, int noteNumber) {
        final starts = held[channel << 7 | noteNumber];

        if (starts == null || starts.isEmpty) {
          return;
        }

        final start = starts.removeAt(0);

        notes.add(
          MidiFileNoteRecord(
            track: track,
            channel: channel,
            key: noteNumber,
            startTick: start.startTick,
            endTick: tick,
            program: start.program,
          ),
        );
      }

      while (position < chunkEnd) {
        tick += readVariableLength();

        if (position >= chunkEnd) {
          break;
        }

        var status = bytes[position];

        if (status >= 0x80) {
          position++;
        } else {
          status = runningStatus;
        }

        if (status == 0xFF) {
          runningStatus = 0;
          final metaType = bytes[position++];
          final length = readVariableLength();
          final metaData = bytes.sublist(
            position,
            (position + length).clamp(0, chunkEnd),
          );

          position += length;

          switch (metaType) {
            case 0x03 when trackName == null:
              trackName = latin1.decode(metaData, allowInvalid: true).trim();
            case 0x51
                when microsecondsPerQuarter == null && metaData.length == 3:
              microsecondsPerQuarter =
                  metaData[0] << 16 | metaData[1] << 8 | metaData[2];
            case 0x58 when beats == null && metaData.length >= 2:
              beats = metaData[0];
              beatType = 1 << metaData[1];
            case 0x59 when fifths == null && metaData.isNotEmpty:
              fifths = metaData[0].toSigned(8);
          }

          continue;
        }

        if (status == 0xF0 || status == 0xF7) {
          runningStatus = 0;
          position += readVariableLength();
          continue;
        }

        if (status < 0x80) {
          throw FormatException('MIDI data without a status at byte $position');
        }

        runningStatus = status;
        final channel = status & 0x0F;
        final command = status & 0xF0;
        final dataLength = command == 0xC0 || command == 0xD0 ? 1 : 2;

        if (position + dataLength > chunkEnd) {
          break;
        }

        final data1 = bytes[position];
        final data2 = dataLength == 2 ? bytes[position + 1] : 0;

        position += dataLength;

        if (command == 0x90 && data2 > 0) {
          (held[channel << 7 | data1] ??= []).add(
            HeldMidiFileNoteRecord(startTick: tick, program: programs[channel]),
          );
        } else if (command == 0x80 || command == 0x90) {
          endNote(channel, data1);
        } else if (command == 0xC0) {
          programs[channel] = data1;
        }
      }

      for (final heldNote in held.entries) {
        final channelKey = heldNote.key;
        final starts = heldNote.value;

        while (starts.isNotEmpty) {
          endNote(channelKey >> 7, channelKey & 0x7F);
        }
      }

      trackNames.add(trackName ?? '');
      offset = chunkEnd;
    }

    return MidiFileContentRecord(
      ticksPerQuarter: division == 0 ? 480 : division,
      microsecondsPerQuarter:
          microsecondsPerQuarter ?? _defaultMicrosecondsPerQuarter,
      beats: beats ?? 4,
      beatType: beatType ?? 4,
      fifths: (fifths ?? 0).clamp(-7, 7),
      trackNames: trackNames,
      notes: notes..sort((a, b) => a.startTick.compareTo(b.startTick)),
    );
  }
}
