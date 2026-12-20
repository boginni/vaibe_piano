import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_note_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/domain/factories/play_along_notes_factory.dart';

class FakePlayAlongNotesFactory implements PlayAlongNotesFactory {
  List<PlayAlongNoteEntity> notes = const [];

  @override
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  }) => notes;
}
