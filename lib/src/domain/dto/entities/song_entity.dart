import 'package:sheet_music/sheet_music.dart';

import 'score_instrument_entity.dart';

class SongEntity {
  const SongEntity({
    required this.title,
    required this.score,
    required this.timing,
    this.programs = const {},
  });

  final String title;
  final ScoreEntity score;
  final TimingEntity timing;

  // Per part, the General MIDI program (0 to 127) the score asks for, when
  // it says.
  final Map<String, int> programs;

  // The parts with pitches: the score's instruments, as the sound and the
  // practice see them.
  List<ScoreInstrumentEntity> get instruments => [
    for (final part in parts)
      if (isPitched(part))
        ScoreInstrumentEntity(
          part: part,
          name: partName(part),
          program: programs[part],
        ),
  ];

  // Whether the part has a staff for each hand.
  bool isTwoHanded(String part) =>
      score.staves.where((staff) => staff.part == part).length > 1;

  // In the order the score shows them.
  List<String> get parts => {
    for (final staff in score.staves) staff.part,
  }.toList();

  String partName(String part) =>
      score.staves.firstWhere((staff) => staff.part == part).name;

  // Whether any of `parts` has a staff for each hand.
  bool hasHands(Set<String> parts) => parts.any(isTwoHanded);

  // The notes the part plays, a tied note once.
  int noteCount(String part) => [
    for (final staff in score.staves)
      if (staff.part == part)
        for (final bar in staff.measures)
          for (final element in bar)
            for (final note in element.notes)
              if (!note.tiedFromBefore) note,
  ].length;

  bool isPitched(String part) => score.staves.any(
    (staff) => staff.part == part && staff.clef != ClefEnum.percussion,
  );
}
