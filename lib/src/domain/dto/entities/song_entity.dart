import 'package:sheet_music/sheet_music.dart';

class SongEntity {
  const SongEntity({
    required this.title,
    required this.score,
    required this.timing,
  });

  final String title;
  final ScoreEntity score;
  final TimingEntity timing;

  // In the order the score shows them.
  List<String> get parts => {
    for (final staff in score.staves) staff.part,
  }.toList();

  String partName(String part) =>
      score.staves.firstWhere((staff) => staff.part == part).name;

  // Whether any of `parts` has a staff for each hand.
  bool hasHands(Set<String> parts) => parts.any(
    (part) => score.staves.where((staff) => staff.part == part).length > 1,
  );

  bool isPitched(String part) => score.staves.any(
    (staff) => staff.part == part && staff.clef != ClefEntity.percussion,
  );
}
