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

      for (final value in NoteLengthModel(restEnd - restStart).split()) {
        elements.add(_writtenElement(offset, value, const []));
        offset += value.quarters;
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
        final last = i == pieces.length - 1;

        elements.add(
          _writtenElement(offset, pieces[i], [
            for (final note in sounding)
              _writtenNote(
                note,
                pieceStart: pieceStart,
                pieceEnd: pieceEnd,
                first: i == 0,
                last: last,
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
        final key = SpelledPitchRecord(
          diatonic: note.diatonic,
          alter: note.alter,
        );

        final keptNote = byPitch[key];

        final startsAtTime = (note.onset - time).abs() < _eps;

        if (keptNote == null || startsAtTime) {
          byPitch[key] = note;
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
    required bool first,
    required bool last,
    required Map<int, int> alters,
  }) {
    final startsHere = first && (note.onset - pieceStart).abs() < _eps;
    final before = !startsHere || note.tieStop;

    final after = !last || note.end > pieceEnd + _eps || note.tieStart;

    var accidental = '';

    if (startsHere) {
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
      tie: before && after
          ? TieEnum.continued
          : before
          ? TieEnum.stop
          : after
          ? TieEnum.start
          : TieEnum.none,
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

  ScoreElementEntity _writtenElement(
    double offset,
    NoteValueRecord value,
    List<ScoreNoteEntity> notes,
  ) => ScoreElementEntity(
    start: barStart + offset,
    offset: offset,
    duration: value.quarters,
    type: value.type,
    dots: value.dots,
    rest: notes.isEmpty,
    notes: notes,
  );
}
