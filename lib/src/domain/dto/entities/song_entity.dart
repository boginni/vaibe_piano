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

  bool isPitched(String part) => score.staves.any(
    (staff) => staff.part == part && staff.clef != ClefEntity.percussion,
  );
}
