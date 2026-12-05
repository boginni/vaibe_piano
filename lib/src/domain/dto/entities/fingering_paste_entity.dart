import 'song_entity.dart';

// What pasting fingering did: `song` with it on its notes, how many notes
// got a finger, and how many lines named notes the song doesn't have.
class FingeringPasteEntity {
  const FingeringPasteEntity({
    required this.song,
    required this.notes,
    required this.unmatched,
  });

  final SongEntity song;
  final int notes;
  final int unmatched;
}
