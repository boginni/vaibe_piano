import 'song_entity.dart';

class FingeringPasteEntity {
  const FingeringPasteEntity({
    required this.song,
    required this.asked,
    required this.found,
    required this.notes,
    required this.failed,
    required this.canRetry,
  });

  final SongEntity song;

  final bool asked;

  final int found;

  final int notes;

  final int failed;

  final bool canRetry;
}
