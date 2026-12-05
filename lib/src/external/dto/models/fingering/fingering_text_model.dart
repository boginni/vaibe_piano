import 'package:sheet_music/sheet_music.dart';

import '../play_along_step_model.dart';
import 'fingering_score_model.dart';

// Reads fingering lines, as FingeringRequestSelectionFormat asks for them:
//
//   FINGERING
//   RH bar 3 beat 2 G4: 1
//   LH bar 4 beat 1.5 C3+E3+G3: 5 3 1
//
// a hand, a bar and beat counted as TextSelectionFormat writes them, notes
// with their octave (lowest first) and a finger for each. Only lines after
// the last FINGERING line are read, when there is one; lines that don't
// start with a hand are not fingering and are skipped.
class FingeringTextModel {
  const FingeringTextModel({
    required this.fingers,
    required this.notes,
    required this.unmatched,
  });

  // Per note key (FingeringScoreModel.key).
  final Map<String, String> fingers;

  // How many notes got a finger.
  final int notes;

  // Lines starting with a hand that aren't well written or name notes the
  // score doesn't have.
  final int unmatched;

  static const _sameTime = 2e-3;

  static final _header = RegExp(
    r'^[\s#*_`>]*fingering[\s*_:`]*$',
    caseSensitive: false,
  );
  static final _hand = RegExp(r'^[\s\-*•>`]*(rh|lh)\b', caseSensitive: false);
  static final _line = RegExp(
    r'^[\s\-*•>`]*(rh|lh)\s*[,:]?\s+bar\s+(\d+)\s*,?\s+beat\s+(\d+(?:\.\d+)?)'
    r'\s*,?\s+(.+?)\s*:\s*([1-5](?:[\s,]+[1-5])*)[\s`]*$',
    caseSensitive: false,
  );
  static final _note = RegExp(
    r'^([A-Ga-g])(♯♯|##|x|♯|#|♭♭|bb|♭|b)?(-?\d)$',
  );

  factory FingeringTextModel.parse(String text, ScoreEntity score) {
    var lines = text.split('\n');
    final header = lines.lastIndexWhere(_header.hasMatch);
    if (header >= 0) {
      lines = lines.sublist(header + 1);
    }
    final hands = PlayAlongStepModel.staffHands(score);
    final fingers = <String, String>{};
    var notes = 0;
    var unmatched = 0;
    for (final line in lines) {
      if (!_hand.hasMatch(line)) {
        continue;
      }
      final found = _read(line, score, hands);
      if (found == null) {
        unmatched++;
        continue;
      }
      fingers.addAll(found);
      notes += found.length;
    }
    return FingeringTextModel(
      fingers: fingers,
      notes: notes,
      unmatched: unmatched,
    );
  }

  // The keys and fingers of one line; null when it doesn't fit the score.
  static Map<String, String>? _read(
    String line,
    ScoreEntity score,
    List<(bool, bool)> hands,
  ) {
    final match = _line.firstMatch(line);
    if (match == null) {
      return null;
    }
    final right = match[1]!.toLowerCase() == 'rh';
    final quarters =
        (int.parse(match[2]!) - 1) * score.beatsPerBar +
        double.parse(match[3]!) -
        1;
    final pitches = [
      for (final name in match[4]!.split('+')) _pitch(name.trim()),
    ];
    final fingers = match[5]!.split(RegExp(r'[\s,]+'));
    if (pitches.contains(null) || pitches.length != fingers.length) {
      return null;
    }
    final found = <String, String>{};
    for (final (i, pitch) in pitches.indexed) {
      final key = _find(score, hands, right: right, quarters, pitch!);
      if (key == null) {
        return null;
      }
      found[key] = fingers[i];
    }
    return found;
  }

  // The key of the note of `pitch` struck at `quarters` on a staff of the
  // hand; a staff of a one-staff part is either hand's.
  static String? _find(
    ScoreEntity score,
    List<(bool, bool)> hands,
    double quarters,
    int pitch, {
    required bool right,
  }) {
    for (final (s, staff) in score.staves.indexed) {
      final (r, l) = hands[s];
      if (!(right ? r : l) || staff.clef == ClefEntity.percussion) {
        continue;
      }
      for (final bar in staff.measures) {
        for (final el in bar) {
          if ((el.start - quarters).abs() > _sameTime) {
            continue;
          }
          for (final note in el.notes) {
            if (FingeringScoreModel.writtenPitch(note) == pitch) {
              return FingeringScoreModel.key(s, el.start, note);
            }
          }
        }
      }
    }
    return null;
  }

  static int? _pitch(String name) {
    final match = _note.firstMatch(name);
    if (match == null) {
      return null;
    }
    final step = 'CDEFGAB'.indexOf(match[1]!.toUpperCase());
    final alter = switch (match[2]) {
      '♯♯' || '##' || 'x' => 2,
      '♯' || '#' => 1,
      '♭' || 'b' => -1,
      '♭♭' || 'bb' => -2,
      _ => 0,
    };
    return (int.parse(match[3]!) + 1) * 12 +
        const [0, 2, 4, 5, 7, 9, 11][step] +
        alter;
  }
}
