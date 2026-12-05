import 'song_entity.dart';

// What pasting an answer to a fingering request did.
class FingeringPasteEntity {
  const FingeringPasteEntity({
    required this.song,
    required this.asked,
    required this.found,
    required this.notes,
    required this.failed,
    required this.canRetry,
  });

  // With the fingering of the lines that fit.
  final SongEntity song;

  // Whether fingering was asked for this song: nothing is read otherwise.
  final bool asked;

  // How many answer lines named a line of the request.
  final int found;

  // How many notes got a finger.
  final int notes;

  // How many lines of the request got no answer that fits.
  final int failed;

  // Whether they can be asked for again in safe mode (they weren't yet).
  final bool canRetry;
}
