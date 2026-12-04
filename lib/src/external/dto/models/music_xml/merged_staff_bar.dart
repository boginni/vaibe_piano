import 'package:sheet_music/sheet_music.dart';

import 'music_xml_note_model.dart';
import 'note_values.dart';

// One staff's bar drawn as a single line of notes, chords and rests, as the
// sheet draws them: the voices are merged, and a note still sounding when
// another starts is cut there and tied on (as music21's chordify does).
// Accidentals are worked out again against the score's single key.
abstract final class MergedStaffBar {
  static const _eps = NoteValues.eps;

  static List<ScoreElementEntity> elements(
    List<MusicXmlNoteModel> notes, {
    required double barStart,
    required double barLength,
    required Map<int, int> keyAlters,
  }) {
    if (notes.isEmpty) {
      return const []; // a whole-bar rest
    }
    final times = {
      for (final t in [
        0.0,
        barLength,
        for (final n in notes) ...[n.onset, n.end],
      ])
        NoteValues.round(t),
    }.where((t) => t >= 0 && t <= barLength).toList()..sort();

    final out = <ScoreElementEntity>[];
    final alters = <int, int>{};
    double? restFrom;

    void rest(double from, double to) {
      var at = from;
      for (final (length, type, dots) in NoteValues.split(to - from)) {
        out.add(_element(barStart, at, length, type, dots, const []));
        at += length;
      }
    }

    for (var i = 0; i + 1 < times.length; i++) {
      final a = times[i];
      final b = times[i + 1];
      final sounding = _sounding(notes, a);
      if (sounding.isEmpty) {
        restFrom ??= a;
        continue;
      }
      if (restFrom != null) {
        rest(restFrom, a);
        restFrom = null;
      }

      final whole = sounding
          .where(
            (n) =>
                (n.onset - a).abs() < _eps &&
                (n.end - b).abs() < _eps &&
                n.type != null,
          )
          .firstOrNull;
      final pieces = whole != null
          ? [(b - a, whole.type!, whole.dots)]
          : NoteValues.split(b - a);

      var at = a;
      for (final (k, (length, type, dots)) in pieces.indexed) {
        final last = k == pieces.length - 1;
        out.add(
          _element(barStart, at, length, type, dots, [
            for (final n in sounding)
              _note(
                n,
                a: a,
                b: b,
                first: k == 0,
                last: last,
                alters: alters,
                keyAlters: keyAlters,
              ),
          ]),
        );
        at += length;
      }
    }
    if (restFrom != null) {
      rest(restFrom, barLength);
    }
    return out;
  }

  // The notes sounding from `at`, one per pitch, low to high.
  static List<MusicXmlNoteModel> _sounding(
    List<MusicXmlNoteModel> notes,
    double at,
  ) {
    final byPitch = <(int, int), MusicXmlNoteModel>{};
    for (final n in notes) {
      if (n.onset <= at + _eps && n.end > at + _eps) {
        final key = (n.diatonic, n.alter);
        final kept = byPitch[key];
        // Two voices on one pitch: the one struck here wins.
        if (kept == null || (n.onset - at).abs() < _eps) {
          byPitch[key] = n;
        }
      }
    }
    return byPitch.values.toList()..sort(
      (x, y) => x.diatonic != y.diatonic
          ? x.diatonic.compareTo(y.diatonic)
          : x.alter.compareTo(y.alter),
    );
  }

  static ScoreNoteEntity _note(
    MusicXmlNoteModel n, {
    required double a,
    required double b,
    required bool first,
    required bool last,
    required Map<int, int> alters,
    required Map<int, int> keyAlters,
  }) {
    final startsHere = first && (n.onset - a).abs() < _eps;
    final before = !startsHere || n.tieStop;
    final after = !last || n.end > b + _eps || n.tieStart;

    var accidental = '';
    if (startsHere) {
      final current = alters[n.diatonic] ?? keyAlters[n.step] ?? 0;
      if (!n.tieStop && current != n.alter) {
        accidental = _sign(n.alter);
      }
      alters[n.diatonic] = n.alter;
    }

    return ScoreNoteEntity(
      step: n.step,
      octave: n.octave,
      alter: n.alter,
      accidental: accidental,
      tie: before && after
          ? TieEntity.continued
          : before
          ? TieEntity.stop
          : after
          ? TieEntity.start
          : TieEntity.none,
      cross: n.cross,
    );
  }

  static String _sign(int alter) => switch (alter) {
    2 => '##',
    1 => '#',
    -1 => 'b',
    -2 => 'bb',
    _ => 'n',
  };

  static ScoreElementEntity _element(
    double barStart,
    double offset,
    double length,
    String type,
    int dots,
    List<ScoreNoteEntity> notes,
  ) => ScoreElementEntity(
    start: barStart + offset,
    offset: offset,
    duration: length,
    type: type,
    dots: dots,
    rest: notes.isEmpty,
    notes: notes,
  );
}
