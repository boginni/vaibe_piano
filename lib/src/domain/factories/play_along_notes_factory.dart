import '../dto/entities/play_along/play_along_note_entity.dart';
import '../dto/entities/play_along/song_entity.dart';

abstract interface class PlayAlongNotesFactory {
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  });
}
