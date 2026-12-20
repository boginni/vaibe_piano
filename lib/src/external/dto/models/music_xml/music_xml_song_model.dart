import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';
import 'package:xml/xml.dart';

import '../../../../domain/dto/entities/play_along/song_entity.dart';
import 'merged_staff_bar_model.dart';
import 'music_xml_note_model.dart';
import 'music_xml_part_model.dart';
import 'note_length_model.dart';
import 'records/measure_span_record.dart';
import 'records/part_name_record.dart';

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
      for (final partElement in root.findAllElements('score-part'))
        partElement.getAttribute('id'): PartNameRecord(
          name: partElement.getElement('part-name')?.innerText.trim() ?? '',
          abbreviation:
              partElement.getElement('part-abbreviation')?.innerText.trim() ??
              '',
        ),
    };

    final programs = <String, int>{};

    for (final partElement in root.findAllElements('score-part')) {
      final programText = partElement
          .findAllElements('midi-program')
          .firstOrNull
          ?.innerText
          .trim();
      final program = int.tryParse(programText ?? '');
      final isGeneralMidiProgram =
          program != null && program >= 1 && program <= 128;

      if (isGeneralMidiProgram) {
        programs[partElement.getAttribute('id') ?? ''] = program - 1;
      }
    }

    final parts = [
      for (final partElement in root.findElements('part'))
        MusicXmlPartModel.fromXml(
          partElement,
          name: names[partElement.getAttribute('id')]?.name ?? '',
          abbreviation:
              names[partElement.getAttribute('id')]?.abbreviation ?? '',
        ),
    ];

    if (parts.isEmpty) {
      throw const FormatException('A MusicXML score without parts');
    }

    final barLength = _barLength(parts);
    final measureSpans = _placeMeasures(parts.first.measures, barLength);
    final bars = measureSpans.isEmpty
        ? 0
        : (measureSpans.last.end / barLength).round();

    final fifths = parts.map((p) => p.fifths).nonNulls.firstOrNull ?? 0;
    final keyAlters = _keyAlters(fifths);

    final staves = <ScoreStaffEntity>[];

    final groups = <List<int>>[];

    for (var partIndex = 0; partIndex < parts.length; partIndex++) {
      final part = parts[partIndex];
      final byStaff = _notesByStaffAndBar(part, measureSpans, barLength, bars);

      final group = <int>[];

      for (var staffIndex = 0; staffIndex < part.clefs.length; staffIndex++) {
        group.add(staves.length);
        staves.add(
          ScoreStaffEntity(
            part: part.id.isEmpty ? 'P${partIndex + 1}' : part.id,
            name: part.name,
            abbreviation: part.abbreviation,
            clef: part.clefs[staffIndex],
            measures: [
              for (var bar = 0; bar < bars; bar++)
                MergedStaffBarModel(
                  byStaff[staffIndex][bar],
                  barStart: (bar * barLength).toDouble(),
                  barLength: barLength.toDouble(),
                  keyAlters: keyAlters,
                ).toElements(),
            ],
          ),
        );
      }

      groups.add(group);
    }

    return MusicXmlSongModel(
      title: _readTitle(root) ?? _fromFileName(fileName),
      score: ScoreEntity(
        sharps: fifths,
        beatsPerBar: barLength,
        bars: bars,
        staves: staves,
        groups: groups,
      ),
      timing: TimingEntity(
        bpm: _readTempo(root),
        beatsPerBar: barLength,
        lead: 0,
        steady: true,
      ),
      programs: {
        for (var i = 0; i < parts.length; i++)
          parts[i].id.isEmpty ? 'P${i + 1}' : parts[i].id:
              ?programs[parts[i].id],
      },
    );
  }

  static int _barLength(List<MusicXmlPartModel> parts) {
    final counts = <int, int>{};

    final measures = parts.first.measures;
    final full = measures.where((m) => !m.partial);

    for (final measure in full.isEmpty ? measures : full) {
      final length = math.max(1, (measure.length - NoteLengthModel.eps).ceil());

      counts[length] = (counts[length] ?? 0) + 1;
    }

    if (counts.isEmpty) {
      return 4;
    }

    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  static List<MeasureSpanRecord> _placeMeasures(
    List<MusicXmlMeasureModel> measures,
    int barLength,
  ) {
    final measureSpans = <MeasureSpanRecord>[];

    var barStart = 0.0;

    for (var i = 0; i < measures.length; i++) {
      final measure = measures[i];
      final room =
          math.max(
            1,
            (measure.length / barLength - NoteLengthModel.eps).ceil(),
          ) *
          barLength;
      final isPickup = i == 0 && measure.length < room;

      measureSpans.add(
        MeasureSpanRecord(
          start: barStart + (isPickup ? room - measure.length : 0),
          end: barStart + room,
        ),
      );

      barStart += room;
    }

    return measureSpans;
  }

  static List<List<List<MusicXmlNoteModel>>> _notesByStaffAndBar(
    MusicXmlPartModel part,
    List<MeasureSpanRecord> measureSpans,
    int barLength,
    int bars,
  ) {
    final staffBars = [
      for (final _ in part.clefs)
        [for (var bar = 0; bar < bars; bar++) <MusicXmlNoteModel>[]],
    ];

    for (var i = 0; i < part.measures.length; i++) {
      final start = measureSpans.elementAtOrNull(i)?.start;

      if (start == null) {
        break;
      }

      for (final note in part.measures[i].notes) {
        final placedNote = note.shifted(quarters: start);
        final firstBar = (NoteLengthModel(placedNote.onset).rounded / barLength)
            .floor();

        final lastBar =
            ((NoteLengthModel(placedNote.end).rounded - NoteLengthModel.eps) /
                    barLength)
                .floor();

        for (var bar = firstBar; bar <= lastBar && bar < bars; bar++) {
          final barStart = (bar * barLength).toDouble();

          staffBars[placedNote.staff - 1][bar].add(
            placedNote
                .clipped(barStart, barStart + barLength)
                .shifted(quarters: -barStart),
          );
        }
      }
    }

    return staffBars;
  }

  static Map<int, int> _keyAlters(int fifths) => fifths >= 0
      ? {
          for (final step in [3, 0, 4, 1, 5, 2, 6].take(fifths)) step: 1,
        }
      : {
          for (final step in [6, 2, 5, 1, 4, 0, 3].take(-fifths)) step: -1,
        };

  static String? _readTitle(XmlElement root) {
    final credits = root.findElements('credit');
    final titled = credits.where(
      (c) => c.getElement('credit-type')?.innerText == 'title',
    );

    return [
      root.getElement('work')?.getElement('work-title')?.innerText,
      root.getElement('movement-title')?.innerText,

      for (final credit in [...titled, ...credits])
        credit.getElement('credit-words')?.innerText,
    ].nonNulls.map((t) => t.trim()).where((t) => t.isNotEmpty).firstOrNull;
  }

  static String _fromFileName(String fileName) {
    final dot = fileName.lastIndexOf('.');

    return (dot > 0 ? fileName.substring(0, dot) : fileName).replaceAll(
      '_',
      ' ',
    );
  }

  static double _readTempo(XmlElement root) {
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
        final isDotted = mark.getElement('beat-unit-dot') != null;

        return perMinute * unit * (isDotted ? 1.5 : 1);
      }
    }

    return _defaultTempo;
  }
}
