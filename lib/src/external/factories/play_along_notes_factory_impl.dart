import '../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/factories/play_along_notes_factory.dart';
import '../dto/models/play_along_note_model.dart';

class PlayAlongNotesFactoryImpl implements PlayAlongNotesFactory {
  const PlayAlongNotesFactoryImpl();

  @override
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  }) => PlayAlongNoteModel.fromScore(song.score, parts: parts);
}
