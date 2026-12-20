import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/note_hold_entity.dart';
import '../dto/entities/play_along/play_along_hands_enum.dart';
import '../dto/entities/play_along/play_along_step_entity.dart';
import '../dto/entities/play_along/song_entity.dart';
import '../dto/entities/play_along/records/note_start_record.dart';

abstract interface class PlayAlongRepository {
  /// Starts waiting at [fromQuarters], returning the first step waited on.
  Future<Result<PlayAlongStepEntity?>> start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  });

  /// Returns whether [note] finished the step waited on.
  Future<Result<bool>> notePlayed(int note);

  Future<Result<PlayAlongStepEntity?>> waitedStep();

  Future<Result<PlayAlongStepEntity?>> startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  });

  Future<Result<int>> countLiveNotes();

  /// Returns how late [note] was struck, in quarters, or null if unexpected.
  Future<Result<double?>> strike(
    int note, {
    required double quarters,
    required double window,
  });

  Future<Result<List<NoteHoldEntity>>> release(
    int note, {
    required double quarters,
    required double window,
  });

  Future<Result<List<NoteHoldEntity>>> pedal({
    required bool isPressed,
    required double quarters,
    required double window,
  });

  Future<Result<List<NoteHoldEntity>>> heldPastEnd(
    double quarters, {
    required double window,
  });

  Future<Result<List<NoteStartRecord>>> pass(
    double quarters, {
    required double window,
  });

  Future<Result<PlayAlongStepEntity?>> upcoming();

  Future<Result<void>> stop();
}
