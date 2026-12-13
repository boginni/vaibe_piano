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
    List<PlayedNoteEntity> later = const [],
  }) {
    if (chord.isEmpty) {
      return score;
    }
    double round(double q) => (q / grid).round() * grid;
    final start = round(chord.map((n) => n.start).reduce(math.min));
    final end = math.max(
      start + grid,
      round(chord.map((n) => n.end).reduce(math.max)),
    );
    final byStaff = <int, List<int>>{};
    for (final played in chord) {
      final notes = byStaff.putIfAbsent(
        WrittenChordModel.staffOf(score, played.note),
        () => [],
      );
      if (!notes.contains(played.note)) {
        notes.add(played.note);
      }
    }
    var written = score;
    for (final MapEntry(key: staff, value: notes) in byStaff.entries) {
      var until = end;
      for (final next in later) {
        final at = round(next.start);
        if (at > start + WrittenChordModel.sameTime &&
            WrittenChordModel.staffOf(score, next.note) == staff) {
          until = math.min(until, at);
        }
      }
      written = WrittenChordModel.writeChord(
        written,
        staff,
        notes..sort(),
        start,
        until,
      );
    }
    return written;
  }
}
