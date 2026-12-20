import '../play_along/play_along_hands_enum.dart';
import '../play_along/practice_mode_enum.dart';

class PracticeRecordEntity {
  const PracticeRecordEntity({
    required this.id,
    required this.songId,
    required this.songTitle,
    required this.startedAt,
    required this.practised,
    required this.mode,
    required this.hands,
    required this.parts,
    required this.speed,
    required this.from,
    required this.until,
    required this.wrong,
  });

  final String id;
  final String songId;
  final String songTitle;
  final DateTime startedAt;
  final Duration practised;

  final PracticeModeEnum mode;
  final PlayAlongHandsEnum hands;
  final Set<String> parts;
  final double speed;

  /// The start of the [PracticeRecordEntity]'s span, in quarter notes.
  final double from;
  final double until;

  final int wrong;
}
