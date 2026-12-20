import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../domain/repositories/sheet_writing_repository.dart';
import '../dto/models/written_chord_model.dart';

class SheetWritingRepositoryImpl implements SheetWritingRepository {
  const SheetWritingRepositoryImpl();

  @override
  ScoreEntity blank(InstrumentViewEnum instrument, {required int beatsPerBar}) {
    ScoreStaffEntity staff(ClefEnum clef) => ScoreStaffEntity(
      part: WrittenChordModel.part,
      name: '',
      abbreviation: '',
      clef: clef,
      measures: const [],
    );
    final staves = switch (instrument) {
      InstrumentViewEnum.piano => [
        staff(ClefEnum.treble),
        staff(ClefEnum.bass),
      ],
      InstrumentViewEnum.violin => [staff(ClefEnum.treble)],
      InstrumentViewEnum.viola => [staff(ClefEnum.alto)],
    };

    return ScoreEntity(
      sharps: 0,
      beatsPerBar: beatsPerBar,
      bars: 0,
      staves: staves,
      groups: [
        if (staves.length > 1) [for (var i = 0; i < staves.length; i++) i],
      ],
    );
  }

  @override
  ScoreEntity withBars(ScoreEntity score, int bars) => bars <= score.bars
      ? score
      : ScoreEntity(
          sharps: score.sharps,
          beatsPerBar: score.beatsPerBar,
          bars: bars,
          staves: score.staves,
          groups: score.groups,
        );

  @override
  ScoreEntity write(
    ScoreEntity score,
    List<PlayedNoteEntity> chord, {
    required double grid,
    List<PlayedNoteEntity> laterNotes = const [],
  }) {
    if (chord.isEmpty) {
      return score;
    }

    double round(double quarters) => (quarters / grid).round() * grid;

    final start = round(chord.map((n) => n.start).reduce(math.min));
    final end = math.max(
      start + grid,
      round(chord.map((n) => n.end).reduce(math.max)),
    );

    final byStaff = <int, List<int>>{};

    for (final playedNote in chord) {
      final notes = byStaff.putIfAbsent(
        WrittenChordModel.staffOf(score, playedNote.note),
        () => [],
      );

      if (notes.contains(playedNote.note) == false) {
        notes.add(playedNote.note);
      }
    }

    var writtenScore = score;

    for (final staffNotes in byStaff.entries) {
      final staff = staffNotes.key;
      final notes = staffNotes.value;

      var notesEnd = end;

      for (final laterNote in laterNotes) {
        final laterStart = round(laterNote.start);

        final doesCutThisChord =
            laterStart > start + WrittenChordModel.sameTime &&
            WrittenChordModel.staffOf(score, laterNote.note) == staff;

        if (doesCutThisChord) {
          notesEnd = math.min(notesEnd, laterStart);
        }
      }

      writtenScore = WrittenChordModel(
        staff: staff,
        notes: notes..sort(),
        start: start,
        end: notesEnd,
      ).writeOn(writtenScore);
    }

    return writtenScore;
  }
}
