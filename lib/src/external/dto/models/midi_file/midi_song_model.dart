import 'dart:math' as math;
import 'dart:typed_data';

import 'package:music_synth/music_synth.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/play_along/song_entity.dart';
import '../music_xml/merged_staff_bar_model.dart';
import '../music_xml/music_xml_note_model.dart';
import '../records/midi_file_note_record.dart';
import 'midi_drum_position_model.dart';
import 'midi_file_reader_model.dart';

/// A MIDI file as a score, fitted to what `sheet_music` draws as MusicXML's
/// are (`MergedStaffBarModel`): a part per track and channel, the notes
/// rounded to sixteenths, the first tempo, time and key signatures, the
/// pitches spelt in that key. A part reaching well across middle C is
/// written on two staves, the right hand's above it; channel 10 is the drums.
class MidiSongModel {
  const MidiSongModel(this.bytes, {required this.fileName});

  final Uint8List bytes;
  final String fileName;

  static const _grid = 0.25;
  static const _middleC = 60;
  static const _percussionChannel = 9;

  /// Below this share of its notes on one side of middle C, a part keeps one
  /// staff.
  static const _twoStaffShare = 0.1;

  SongEntity get entity {
    final content = MidiFileReaderModel(bytes).content;

    if (content.notes.isEmpty) {
      throw const FormatException('A MIDI file without notes');
    }

    double quarters(int tick) =>
        (tick / content.ticksPerQuarter / _grid).round() * _grid;

    final barLength = math.max(
      1,
      (content.beats * 4 / content.beatType).round(),
    );
    final byPart = <int, List<MidiFileNoteRecord>>{};

    for (final note in content.notes) {
      (byPart[note.track << 4 | note.channel] ??= []).add(note);
    }

    final partKeys = byPart.keys.toList()..sort();
    final lastEnd = content.notes
        .map(
          (note) => math.max(
            quarters(note.endTick),
            quarters(note.startTick) + _grid,
          ),
        )
        .reduce(math.max);
    final bars = math.max(1, (lastEnd / barLength - 1e-6).ceil());
    final hasTitleTrack =
        content.trackNames.length > 1 &&
        content.trackNames.first.isNotEmpty &&
        content.notes.every((note) => note.track != 0);
    final titleTrack = hasTitleTrack ? 0 : null;
    final keyAlters = content.fifths >= 0
        ? {
            for (final step in [3, 0, 4, 1, 5, 2, 6].take(content.fifths))
              step: 1,
          }
        : {
            for (final step in [6, 2, 5, 1, 4, 0, 3].take(-content.fifths))
              step: -1,
          };

    final staves = <ScoreStaffEntity>[];
    final groups = <List<int>>[];
    final programs = <String, int>{};

    for (var index = 0; index < partKeys.length; index++) {
      final notes = byPart[partKeys[index]]!;
      final part = 'P${index + 1}';
      final percussion = notes.first.channel == _percussionChannel;
      final trackName =
          content.trackNames.elementAtOrNull(notes.first.track) ?? '';
      final fallbackName = percussion
          ? 'Drums'
          : _instrumentName(notes.first.program);
      final hasOwnName =
          trackName.isNotEmpty && notes.first.track != titleTrack;
      final name = hasOwnName ? trackName : fallbackName;
      final upper = notes.where((note) => note.key >= _middleC).length;
      final twoStaves =
          !percussion &&
          upper >= notes.length * _twoStaffShare &&
          notes.length - upper >= notes.length * _twoStaffShare;
      final List<ClefEnum> clefs;

      if (percussion) {
        clefs = [ClefEnum.percussion];
      } else if (twoStaves) {
        clefs = [ClefEnum.treble, ClefEnum.bass];
      } else {
        clefs = [upper * 2 >= notes.length ? ClefEnum.treble : ClefEnum.bass];
      }

      final staffBars = [
        for (final _ in clefs)
          [for (var bar = 0; bar < bars; bar++) <MusicXmlNoteModel>[]],
      ];

      for (final note in notes) {
        final onset = quarters(note.startTick);
        final duration = math.max(_grid, quarters(note.endTick) - onset);
        final placedNote = percussion
            ? MidiDrumPositionModel(note.key)
                  .placed(onset: onset, duration: duration)
            : _spelledNote(
                note.key,
                fifths: content.fifths,
                staff: twoStaves && note.key < _middleC ? 2 : 1,
                onset: onset,
                duration: duration,
              );
        final firstBar = (placedNote.onset / barLength).floor();
        final lastBar = ((placedNote.end - 1e-6) / barLength).floor();

        for (var bar = firstBar; bar <= lastBar && bar < bars; bar++) {
          final barStart = (bar * barLength).toDouble();

          staffBars[placedNote.staff - 1][bar].add(
            placedNote
                .clipped(barStart, barStart + barLength)
                .shifted(quarters: -barStart),
          );
        }
      }

      final group = <int>[];

      for (var staffIndex = 0; staffIndex < clefs.length; staffIndex++) {
        group.add(staves.length);
        staves.add(
          ScoreStaffEntity(
            part: part,
            name: name,
            abbreviation: '',
            clef: clefs[staffIndex],
            measures: [
              for (var bar = 0; bar < bars; bar++)
                MergedStaffBarModel(
                  staffBars[staffIndex][bar],
                  barStart: (bar * barLength).toDouble(),
                  barLength: barLength.toDouble(),
                  keyAlters: percussion ? const {} : keyAlters,
                ).toElements(),
            ],
          ),
        );
      }

      groups.add(group);

      if (percussion == false) {
        programs[part] = notes.first.program;
      }
    }

    return SongEntity(
      title: titleTrack == null
          ? _fromFileName(fileName)
          : content.trackNames.first,
      score: ScoreEntity(
        sharps: content.fifths,
        beatsPerBar: barLength,
        bars: bars,
        staves: staves,
        groups: groups,
      ),
      timing: TimingEntity(
        bpm: 60000000 / content.microsecondsPerQuarter,
        beatsPerBar: barLength,
        lead: 0,
        steady: true,
      ),
      programs: programs,
    );
  }

  /// In a key with sharps a black key is the sharp of the note below; with
  /// flats, the flat of the one above.
  static MusicXmlNoteModel _spelledNote(
    int noteNumber, {
    required int fifths,
    required int staff,
    required double onset,
    required double duration,
  }) {
    final pitchClass = noteNumber % 12;
    final steps = fifths >= 0
        ? const [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6]
        : const [0, 1, 1, 2, 2, 3, 4, 4, 5, 5, 6, 6];
    const naturals = [0, 2, 4, 5, 7, 9, 11];
    final step = steps[pitchClass];

    return MusicXmlNoteModel(
      staff: staff,
      onset: onset,
      duration: duration,
      step: step,
      octave: noteNumber ~/ 12 - 1,
      alter: pitchClass - naturals[step],
    );
  }

  static String _instrumentName(int program) => GeneralMidiInstrumentEnum
      .values[program.clamp(0, GeneralMidiInstrumentEnum.values.length - 1)]
      .name
      .replaceAllMapped(RegExp('(?<=[a-z])(?=[A-Z0-9])'), (_) => ' ')
      .replaceFirstMapped(RegExp('^.'), (match) => match[0]!.toUpperCase());

  static String _fromFileName(String fileName) {
    final dot = fileName.lastIndexOf('.');

    return (dot > 0 ? fileName.substring(0, dot) : fileName).replaceAll(
      '_',
      ' ',
    );
  }
}
