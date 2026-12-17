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

  final Map<String, int> programs;

  List<ScoreInstrumentEntity> get instruments => [
    for (final part in parts)
      ScoreInstrumentEntity(
        part: part,
        name: partName(part),
        program: programs[part],
        percussion: !isPitched(part),
      ),
  ];

  List<ScoreInstrumentEntity> get pitchedInstruments => [
    for (final instrument in instruments)
      if (instrument.percussion == false) instrument,
  ];

  Set<String> get percussionParts => {
    for (final part in parts)
      if (isPitched(part) == false) part,
  };

  bool isTwoHanded(String part) =>
      score.staves.where((staff) => staff.part == part).length > 1;

  List<String> get parts => {
    for (final staff in score.staves) staff.part,
  }.toList();

  String partName(String part) =>
      score.staves.firstWhere((staff) => staff.part == part).name;

  bool hasHands(Set<String> parts) => parts.any(isTwoHanded);

  int noteCount(String part) => [
    for (final staff in score.staves)
      if (staff.part == part)
        for (final bar in staff.measures)
          for (final element in bar)
            for (final note in element.notes)
              if (note.tiedFromBefore == false) note,
  ].length;

  bool isPitched(String part) => score.staves.any(
    (staff) => staff.part == part && staff.clef != ClefEnum.percussion,
  );
}
