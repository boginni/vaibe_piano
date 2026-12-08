import '../dto/entities/play_along/play_along_hands_enum.dart';
import '../dto/entities/play_along/play_along_note_entity.dart';
import '../dto/entities/play_along/play_along_step_entity.dart';
import '../dto/entities/play_along/song_entity.dart';

abstract interface class PlayAlongRepository {
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  });

  void notePlayed(int note);

  PlayAlongStepEntity? startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
  });

  bool strike(int note, {required double at, required double window});

  List<(double, int)> pass(double at, {required double window});

  PlayAlongStepEntity? upcoming();

  void stop();

  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  });
}
