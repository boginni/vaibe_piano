import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';
import 'package:xml/xml.dart';

import 'music_xml_note_model.dart';
import 'note_values.dart';

class MusicXmlMeasureModel {
  const MusicXmlMeasureModel({
    required this.length,
    required this.notes,
    this.partial = false,
  });

  // In quarter notes: its time signature's, or what it holds when it is a
  // partial bar (a pickup).
  final double length;
  final List<MusicXmlNoteModel> notes;

  // Marked as shorter than its time signature (a pickup, half a bar split
  // at a repeat).
  final bool partial;
}

class MusicXmlPartModel {
  const MusicXmlPartModel({
    required this.id,
    required this.name,
    required this.abbreviation,
    required this.clefs,
    required this.fifths,
    required this.measures,
  });

  static const _steps = 'CDEFGAB';

  final String id;
  final String name;
  final String abbreviation;

  // One per staff, the first each staff has; later clef changes are drawn
  // in it.
  final List<ClefEntity> clefs;

  // The first key signature: > 0 sharps, < 0 flats.
  final int? fifths;
  final List<MusicXmlMeasureModel> measures;

  factory MusicXmlPartModel.fromXml(
    XmlElement part, {
    required String name,
    required String abbreviation,
  }) {
    var divisions = 1.0;
    var staves = 1;
    var time = 4.0;
    int? fifths;
    final clefs = <int, (ClefEntity, int)>{};
    final measures = <MusicXmlMeasureModel>[];

    double length(XmlElement el) =>
        (double.tryParse(el.getElement('duration')?.innerText ?? '') ?? 0) /
        divisions;

    for (final measure in part.findElements('measure')) {
      var at = 0.0;
      var reached = 0.0;
      var lastOnset = 0.0;
      final notes = <MusicXmlNoteModel>[];

      for (final el in measure.childElements) {
        switch (el.name.local) {
          case 'attributes':
            divisions =
                double.tryParse(el.getElement('divisions')?.innerText ?? '') ??
                divisions;
            staves =
                int.tryParse(el.getElement('staves')?.innerText ?? '') ??
                staves;
            fifths ??= int.tryParse(
              el.getElement('key')?.getElement('fifths')?.innerText ?? '',
            );
            final signature = el.getElement('time');
            final beats = signature?.getElement('beats')?.innerText;
            final beatType = signature?.getElement('beat-type')?.innerText;
            if (beats != null && beatType != null) {
              time = NoteValues.quartersOfTime(beats, beatType);
            }
            for (final clef in el.findElements('clef')) {
              final number = int.tryParse(clef.getAttribute('number') ?? '');
              clefs.putIfAbsent(number ?? 1, () => _clef(clef));
            }
          case 'backup':
            at -= length(el);
          case 'forward':
            at += length(el);
            reached = math.max(reached, at);
          case 'note':
            if (el.getElement('grace') != null) {
              continue;
            }
            final duration = length(el);
            final chord = el.getElement('chord') != null;
            final onset = chord ? lastOnset : at;
            if (!chord) {
              lastOnset = at;
              at += duration;
              reached = math.max(reached, at);
            }
            if (el.getElement('cue') != null || el.getElement('rest') != null) {
              continue;
            }
            final note = _note(el, onset: onset, duration: duration);
            if (note != null) {
              notes.add(note);
            }
        }
      }
      final partial = measure.getAttribute('implicit') == 'yes';
      measures.add(
        MusicXmlMeasureModel(
          length: partial ? reached : math.max(time, reached),
          notes: notes,
          partial: partial,
        ),
      );
    }

    final staffClefs = [
      for (var s = 1; s <= staves; s++) clefs[s] ?? (ClefEntity.treble, 0),
    ];
    return MusicXmlPartModel(
      id: part.getAttribute('id') ?? '',
      name: name,
      abbreviation: abbreviation,
      clefs: [for (final (clef, _) in staffClefs) clef],
      fifths: fifths,
      measures: [
        for (final m in measures)
          MusicXmlMeasureModel(
            length: m.length,
            partial: m.partial,
            notes: [
              for (final n in m.notes)
                if (n.staff <= staves)
                  n.shifted(octaves: staffClefs[n.staff - 1].$2),
            ],
          ),
      ],
    );
  }

  // The sheet's clef, and the octaves to move notes by to draw them in it.
  // MusicXML writes the sounding pitch under an octave clef, while a
  // bass8vb staff holds notes as written, an octave up.
  static (ClefEntity, int) _clef(XmlElement clef) {
    final octave =
        int.tryParse(clef.getElement('clef-octave-change')?.innerText ?? '') ??
        0;
    return switch (clef.getElement('sign')?.innerText) {
      'F' when octave == -1 => (ClefEntity.bass8vb, 1),
      'F' => (ClefEntity.bass, 0),
      'percussion' => (ClefEntity.percussion, 0),
      _ => (ClefEntity.treble, 0),
    };
  }

  static MusicXmlNoteModel? _note(
    XmlElement el, {
    required double onset,
    required double duration,
  }) {
    final pitch = el.getElement('pitch');
    final unpitched = el.getElement('unpitched');
    final String? step;
    final String? octave;
    if (pitch != null) {
      step = pitch.getElement('step')?.innerText;
      octave = pitch.getElement('octave')?.innerText;
    } else {
      step = unpitched?.getElement('display-step')?.innerText;
      octave = unpitched?.getElement('display-octave')?.innerText;
    }
    final stepIndex = step == null ? -1 : _steps.indexOf(step.trim());
    final octaveNumber = int.tryParse(octave ?? '');
    if (stepIndex < 0 || octaveNumber == null || duration <= 0) {
      return null;
    }
    final ties = [
      for (final tie in el.findElements('tie')) tie.getAttribute('type'),
    ];
    return MusicXmlNoteModel(
      staff: int.tryParse(el.getElement('staff')?.innerText ?? '') ?? 1,
      onset: onset,
      duration: duration,
      step: stepIndex,
      octave: octaveNumber,
      alter:
          double.tryParse(
            pitch?.getElement('alter')?.innerText ?? '',
          )?.round() ??
          0,
      type: el.getElement('type')?.innerText,
      dots: el.findElements('dot').length,
      tieStart: ties.contains('start'),
      tieStop: ties.contains('stop'),
      cross: el.getElement('notehead')?.innerText == 'x',
    );
  }
}
