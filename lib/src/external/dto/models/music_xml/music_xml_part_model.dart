import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';
import 'package:xml/xml.dart';

import 'music_xml_note_model.dart';
import 'note_length_model.dart';
import 'records/staff_clef_record.dart';

class MusicXmlMeasureModel {
  const MusicXmlMeasureModel({
    required this.length,
    required this.notes,
    this.partial = false,
  });

  final double length;
  final List<MusicXmlNoteModel> notes;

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

  final List<ClefEnum> clefs;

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

    final clefs = <int, StaffClefRecord>{};

    final measures = <MusicXmlMeasureModel>[];

    double length(XmlElement el) =>
        (double.tryParse(el.getElement('duration')?.innerText ?? '') ?? 0) /
        divisions;

    for (final measure in part.findElements('measure')) {
      var position = 0.0;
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
              time = NoteLengthModel.ofTimeSignature(beats, beatType).quarters;
            }

            for (final clef in el.findElements('clef')) {
              final number = int.tryParse(clef.getAttribute('number') ?? '');

              clefs.putIfAbsent(number ?? 1, () => _readClef(clef));
            }

          case 'backup':
            position -= length(el);
          case 'forward':
            position += length(el);
            reached = math.max(reached, position);
          case 'note':
            if (el.getElement('grace') != null) {
              continue;
            }

            final duration = length(el);
            final chord = el.getElement('chord') != null;
            final onset = chord ? lastOnset : position;

            if (chord == false) {
              lastOnset = position;
              position += duration;
              reached = math.max(reached, position);
            }

            final isCueOrRest =
                el.getElement('cue') != null || el.getElement('rest') != null;

            if (isCueOrRest) {
              continue;
            }

            final note = _readNote(el, onset: onset, duration: duration);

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
      for (var staff = 1; staff <= staves; staff++)
        clefs[staff] ??
            const StaffClefRecord(clef: ClefEnum.treble, octavesUp: 0),
    ];

    return MusicXmlPartModel(
      id: part.getAttribute('id') ?? '',
      name: name,
      abbreviation: abbreviation,
      clefs: [for (final staffClef in staffClefs) staffClef.clef],
      fifths: fifths,
      measures: [
        for (final measure in measures)
          MusicXmlMeasureModel(
            length: measure.length,
            partial: measure.partial,
            notes: [
              for (final note in measure.notes)
                if (note.staff <= staves)
                  note.shifted(octaves: staffClefs[note.staff - 1].octavesUp),
            ],
          ),
      ],
    );
  }

  static StaffClefRecord _readClef(XmlElement clef) {
    final octave =
        int.tryParse(clef.getElement('clef-octave-change')?.innerText ?? '') ??
        0;

    return switch (clef.getElement('sign')?.innerText) {
      'F' when octave == -1 => const StaffClefRecord(
        clef: ClefEnum.bass8vb,
        octavesUp: 1,
      ),
      'F' => const StaffClefRecord(
        clef: ClefEnum.bass,
        octavesUp: 0,
      ),
      'percussion' => const StaffClefRecord(
        clef: ClefEnum.percussion,
        octavesUp: 0,
      ),
      'C' when clef.getElement('line')?.innerText == '3' =>
        const StaffClefRecord(
          clef: ClefEnum.alto,
          octavesUp: 0,
        ),
      _ => const StaffClefRecord(
        clef: ClefEnum.treble,
        octavesUp: 0,
      ),
    };
  }

  static MusicXmlNoteModel? _readNote(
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

    final isUnreadable = stepIndex < 0 || octaveNumber == null || duration <= 0;

    if (isUnreadable) {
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
