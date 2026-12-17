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

  List<ScoreInstrumentEntity> get pitchedInstruments => instruments
      .where((instrument) => instrument.percussion == false)
      .toList();

  Set<String> get percussionParts =>
      parts.where((part) => isPitched(part) == false).toSet();

  bool isTwoHanded(String part) =>
      score.staves.where((staff) => staff.part == part).length > 1;

  List<String> get parts => {
    for (final staff in score.staves) staff.part,
  }.toList();

  String partName(String part) =>
      score.staves.firstWhere((staff) => staff.part == part).name;

  bool hasHands(Set<String> parts) => parts.any(isTwoHanded);

  int noteCount(String part) {
    final partStaves = score.staves.where((staff) => staff.part == part);
    var count = 0;

    for (final staff in partStaves) {
      for (final bar in staff.measures) {
        for (final element in bar) {
          count += element.notes
              .where((note) => note.tiedFromBefore == false)
              .length;
        }
      }
    }

    return count;
  }

  bool isPitched(String part) => score.staves.any(
    (staff) => staff.part == part && staff.clef != ClefEnum.percussion,
  );
}
