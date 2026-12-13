import '../play_along/play_along_hands_enum.dart';
import '../play_along/practice_mode_enum.dart';

/// One stretch of practice on a song, from starting to stopping, waiting or
/// live; how well a live one went is a ScoreAttemptEntity. Never changed once
/// kept, so the records of several computers only have to be put together.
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

  /// The span practised, in quarter notes.
  final double from;
  final double until;

  final int wrong;
}
