import 'package:sheet_music/sheet_music.dart';

final class LabelledStaffRecord {
  const LabelledStaffRecord({
    required this.label,
    required this.staff,
  });

  final String label;
  final ScoreStaffEntity staff;
}
