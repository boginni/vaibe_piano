import 'package:sheet_music/sheet_music.dart';

import 'music_xml_note_model.dart';
import 'note_length_model.dart';
import '../records/note_value_record.dart';
import '../records/spelled_pitch_record.dart';

class MergedStaffBarModel {
  const MergedStaffBarModel(
    this.notes, {
    required this.barStart,
    required this.barLength,
    required this.keyAlters,
  });

  final List<MusicXmlNoteModel> notes;
  final double barStart;
  final double barLength;
  final Map<int, int> keyAlters;

  static const _eps = NoteLengthModel.eps;

  List<ScoreElementEntity> toElements() {
    if (notes.isEmpty) {
      return const [];
    }

    final times = {
      for (final time in [
        0.0,
        barLength,
        for (final note in notes) ...[note.onset, note.end],
      ])
        NoteLengthModel(time).rounded,
    }.where((t) => t >= 0 && t <= barLength).toList()..sort();

    final elements = <ScoreElementEntity>[];

    final alters = <int, int>{};
    double? restFrom;

    void rest(double restStart, double restEnd) {
      var offset = restStart;

      for (final noteValue in NoteLengthModel(restEnd - restStart).split()) {
        elements.add(_writtenElement(offset, noteValue, const []));
        offset += noteValue.quarters;
      }
    }

    for (var i = 0; i + 1 < times.length; i++) {
      final pieceStart = times[i];
      final pieceEnd = times[i + 1];
      final sounding = _soundingAt(pieceStart);

      if (sounding.isEmpty) {
        restFrom ??= pieceStart;
        continue;
      }

      if (restFrom != null) {
        rest(restFrom, pieceStart);
        restFrom = null;
      }

      final unsplitNote = sounding
          .where(
            (n) =>
                (n.onset - pieceStart).abs() < _eps &&
                (n.end - pieceEnd).abs() < _eps &&
                n.type != null,
          )
          .firstOrNull;
      final pieces = unsplitNote != null
          ? [
              NoteValueRecord(
                quarters: pieceEnd - pieceStart,
                type: unsplitNote.type!,
                dots: unsplitNote.dots,
              ),
            ]
          : NoteLengthModel(pieceEnd - pieceStart).split();

      var offset = pieceStart;

      for (var i = 0; i < pieces.length; i++) {
        final isLast = i == pieces.length - 1;

        elements.add(
          _writtenElement(offset, pieces[i], [
            for (final note in sounding)
              _writtenNote(
                note,
                pieceStart: pieceStart,
                pieceEnd: pieceEnd,
                isFirst: i == 0,
                isLast: isLast,
                alters: alters,
              ),
          ]),
        );

        offset += pieces[i].quarters;
      }
    }

    if (restFrom != null) {
      rest(restFrom, barLength);
    }

    return elements;
  }

  List<MusicXmlNoteModel> _soundingAt(double time) {
    final byPitch = <SpelledPitchRecord, MusicXmlNoteModel>{};
    final justAfter = time + _eps;

    for (final note in notes) {
      if (note.onset <= justAfter && note.end > justAfter) {
        final spelledPitch = SpelledPitchRecord(
          diatonic: note.diatonic,
          alter: note.alter,
        );

        final keptNote = byPitch[spelledPitch];

        final doesStartAtTime = (note.onset - time).abs() < _eps;

        if (keptNote == null || doesStartAtTime) {
          byPitch[spelledPitch] = note;
        }
      }
    }

    return byPitch.values.toList()..sort(
      (x, y) => x.diatonic != y.diatonic
          ? x.diatonic.compareTo(y.diatonic)
          : x.alter.compareTo(y.alter),
    );
  }

  ScoreNoteEntity _writtenNote(
    MusicXmlNoteModel note, {
    required double pieceStart,
    required double pieceEnd,
    required bool isFirst,
    required bool isLast,
    required Map<int, int> alters,
  }) {
    final doesStartHere = isFirst && (note.onset - pieceStart).abs() < _eps;
    final isTiedBefore = !doesStartHere || note.tieStop;

    final isTiedAfter = !isLast || note.end > pieceEnd + _eps || note.tieStart;

    var accidental = '';

    if (doesStartHere) {
      final currentAlter = alters[note.diatonic] ?? keyAlters[note.step] ?? 0;

      if (note.tieStop == false && currentAlter != note.alter) {
        accidental = _accidentalSign(note.alter);
      }

      alters[note.diatonic] = note.alter;
    }

    return ScoreNoteEntity(
      step: note.step,
      octave: note.octave,
      alter: note.alter,
      accidental: accidental,
      tie: _tieBetween(isTiedBefore: isTiedBefore, isTiedAfter: isTiedAfter),
      cross: note.cross,
    );
  }

  String _accidentalSign(int alter) => switch (alter) {
    2 => '##',
    1 => '#',
    -1 => 'b',
    -2 => 'bb',
    _ => 'n',
  };

  TieEnum _tieBetween({required bool isTiedBefore, required bool isTiedAfter}) {
    if (isTiedBefore && isTiedAfter) {
      return TieEnum.continued;
    }

    if (isTiedBefore) {
      return TieEnum.stop;
    }

    if (isTiedAfter) {
      return TieEnum.start;
    }

    return TieEnum.none;
  }

  ScoreElementEntity _writtenElement(
    double offset,
    NoteValueRecord noteValue,
    List<ScoreNoteEntity> notes,
  ) => ScoreElementEntity(
    start: barStart + offset,
    offset: offset,
    duration: noteValue.quarters,
    type: noteValue.type,
    dots: noteValue.dots,
    rest: notes.isEmpty,
    notes: notes,
  );
}
