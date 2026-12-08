import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';
import 'package:xml/xml.dart';

import '../../../../domain/dto/entities/song_entity.dart';
import 'merged_staff_bar.dart';
import 'music_xml_note_model.dart';
import 'music_xml_part_model.dart';
import 'note_values.dart';

// A partwise MusicXML score, fitted to what the sheet draws:
// - one line of notes per staff (voices are merged and tied);
// - bars of one length, the one most bars have: a shorter bar ends in
//   rests (a pickup starts with them), a longer one (a cadenza) runs on
//   over as many bars as it needs;
// - the first key signature and the first tempo throughout;
// - repeats played straight through, as written.
class MusicXmlSongModel extends SongEntity {
  const MusicXmlSongModel({
    required super.title,
    required super.score,
    required super.timing,
    super.programs,
  });

  static const _defaultTempo = 100.0;

  factory MusicXmlSongModel.fromXml(String xml, {required String fileName}) {
    final root = XmlDocument.parse(xml).rootElement;
    if (root.name.local != 'score-partwise') {
      throw FormatException('Not a partwise MusicXML score: ${root.name}');
    }
    final names = {
      for (final p in root.findAllElements('score-part'))
        p.getAttribute('id'): (
          p.getElement('part-name')?.innerText.trim() ?? '',
          p.getElement('part-abbreviation')?.innerText.trim() ?? '',
        ),
    };
    // MusicXML counts programs from 1.
    final programs = {
      for (final p in root.findAllElements('score-part'))
        if (int.tryParse(
              p.findAllElements('midi-program').firstOrNull?.innerText.trim() ??
                  '',
            )
            case final program? when program >= 1 && program <= 128)
          p.getAttribute('id') ?? '': program - 1,
    };
    final parts = [
      for (final p in root.findElements('part'))
        MusicXmlPartModel.fromXml(
          p,
          name: names[p.getAttribute('id')]?.$1 ?? '',
          abbreviation: names[p.getAttribute('id')]?.$2 ?? '',
        ),
    ];
    if (parts.isEmpty) {
      throw const FormatException('A MusicXML score without parts');
    }

    final barLength = _barLength(parts);
    final placed = _place(parts.first.measures, barLength);
    final bars = placed.isEmpty ? 0 : (placed.last.$2 / barLength).round();
    final fifths = parts.map((p) => p.fifths).nonNulls.firstOrNull ?? 0;
    final keyAlters = _keyAlters(fifths);

    final staves = <ScoreStaffEntity>[];
    final groups = <List<int>>[];
    for (final (p, part) in parts.indexed) {
      final byStaff = _notesByStaffAndBar(part, placed, barLength, bars);
      final group = <int>[];
      for (final (s, clef) in part.clefs.indexed) {
        group.add(staves.length);
        staves.add(
          ScoreStaffEntity(
            part: part.id.isEmpty ? 'P${p + 1}' : part.id,
            name: part.name,
            abbreviation: part.abbreviation,
            clef: clef,
            measures: [
              for (var bar = 0; bar < bars; bar++)
                MergedStaffBar.elements(
                  byStaff[s][bar],
                  barStart: (bar * barLength).toDouble(),
                  barLength: barLength.toDouble(),
                  keyAlters: keyAlters,
                ),
            ],
          ),
        );
      }
      groups.add(group);
    }

    return MusicXmlSongModel(
      title: _title(root) ?? _fromFileName(fileName),
      score: ScoreEntity(
        sharps: fifths,
        beatsPerBar: barLength,
        bars: bars,
        staves: staves,
        groups: groups,
      ),
      timing: TimingEntity(
        bpm: _tempo(root),
        beatsPerBar: barLength,
        lead: 0,
        steady: true,
      ),
      programs: {
        for (final (p, part) in parts.indexed)
          part.id.isEmpty ? 'P${p + 1}' : part.id: ?programs[part.id],
      },
    );
  }

  // In whole quarter notes, the length most full bars have.
  static int _barLength(List<MusicXmlPartModel> parts) {
    final counts = <int, int>{};
    final measures = parts.first.measures;
    final full = measures.where((m) => !m.partial);
    for (final m in full.isEmpty ? measures : full) {
      final length = math.max(1, (m.length - NoteValues.eps).ceil());
      counts[length] = (counts[length] ?? 0) + 1;
    }
    if (counts.isEmpty) {
      return 4;
    }
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  // Where each written bar's music starts and its room ends, in quarter
  // notes from the start of the sheet.
  static List<(double, double)> _place(
    List<MusicXmlMeasureModel> measures,
    int barLength,
  ) {
    final placed = <(double, double)>[];
    var at = 0.0;
    for (final (i, m) in measures.indexed) {
      final room =
          math.max(1, (m.length / barLength - NoteValues.eps).ceil()) *
          barLength;
      final pickup = i == 0 && m.length < room;
      placed.add((at + (pickup ? room - m.length : 0), at + room));
      at += room;
    }
    return placed;
  }

  // Per staff, per bar of the sheet: the notes in it, cut at its bar lines.
  static List<List<List<MusicXmlNoteModel>>> _notesByStaffAndBar(
    MusicXmlPartModel part,
    List<(double, double)> placed,
    int barLength,
    int bars,
  ) {
    final out = [
      for (final _ in part.clefs)
        [for (var b = 0; b < bars; b++) <MusicXmlNoteModel>[]],
    ];
    for (final (i, m) in part.measures.indexed) {
      final start = placed.elementAtOrNull(i)?.$1;
      if (start == null) {
        break;
      }
      for (final note in m.notes) {
        final n = note.shifted(by: start);
        final first = (NoteValues.round(n.onset) / barLength).floor();
        final last = ((NoteValues.round(n.end) - NoteValues.eps) / barLength)
            .floor();
        for (var bar = first; bar <= last && bar < bars; bar++) {
          final from = (bar * barLength).toDouble();
          out[n.staff - 1][bar].add(
            n.clipped(from, from + barLength).shifted(by: -from),
          );
        }
      }
    }
    return out;
  }

  static Map<int, int> _keyAlters(int fifths) => fifths >= 0
      ? {
          for (final step in [3, 0, 4, 1, 5, 2, 6].take(fifths)) step: 1,
        }
      : {
          for (final step in [6, 2, 5, 1, 4, 0, 3].take(-fifths)) step: -1,
        };

  static String? _title(XmlElement root) {
    final credits = root.findElements('credit');
    final titled = credits.where(
      (c) => c.getElement('credit-type')?.innerText == 'title',
    );
    return [
      root.getElement('work')?.getElement('work-title')?.innerText,
      root.getElement('movement-title')?.innerText,
      for (final c in [...titled, ...credits])
        c.getElement('credit-words')?.innerText,
    ].nonNulls.map((t) => t.trim()).where((t) => t.isNotEmpty).firstOrNull;
  }

  static String _fromFileName(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return (dot > 0 ? fileName.substring(0, dot) : fileName).replaceAll(
      '_',
      ' ',
    );
  }

  // In quarter notes a minute: <sound tempo> is always counted in quarters;
  // a metronome mark is counted in its own beat unit.
  static double _tempo(XmlElement root) {
    for (final sound in root.findAllElements('sound')) {
      final tempo = double.tryParse(sound.getAttribute('tempo') ?? '');
      if (tempo != null && tempo > 0) {
        return tempo;
      }
    }
    for (final mark in root.findAllElements('metronome')) {
      final perMinute = double.tryParse(
        mark.getElement('per-minute')?.innerText ?? '',
      );
      final unit = switch (mark.getElement('beat-unit')?.innerText) {
        'whole' => 4.0,
        'half' => 2.0,
        'quarter' => 1.0,
        'eighth' => 0.5,
        '16th' => 0.25,
        _ => null,
      };
      if (perMinute != null && unit != null) {
        final dotted = mark.getElement('beat-unit-dot') != null;
        return perMinute * unit * (dotted ? 1.5 : 1);
      }
    }
    return _defaultTempo;
  }
}
