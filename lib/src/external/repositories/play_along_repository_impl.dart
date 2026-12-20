import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/play_along/note_hold_entity.dart';
import '../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/repositories/play_along_repository.dart';
import '../dto/models/held_note_model.dart';
import '../dto/models/play_along_note_model.dart';
import '../dto/models/play_along_step_model.dart';
import '../stores/play_along_progress_store.dart';
import '../../domain/dto/entities/play_along/records/note_start_record.dart';

class PlayAlongRepositoryImpl implements PlayAlongRepository {
  const PlayAlongRepositoryImpl({
    required this.store,
    this.freeGap = 0.5,
  });

  final PlayAlongProgressStore store;

  /// The [PlayAlongRepositoryImpl]'s release margin, in quarter notes.
  final double freeGap;

  @override
  Future<Result<PlayAlongStepEntity?>> start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  }) async {
    final allSteps = PlayAlongStepModel.fromScore(song.score, parts: parts);
    final stepsUntilEnd = untilQuarters == null
        ? allSteps
        : allSteps.where((step) => step.quarters < untilQuarters).toList();

    store.steps = PlayAlongStepModel.ofHands(stepsUntilEnd, hands);

    store.hands = hands;

    store.waitedStep = store.steps.indexWhere(
      (step) => step.quarters >= fromQuarters,
    );

    if (store.waitedStep < 0) {
      store.waitedStep = store.steps.length;
    }

    store.struckNotes.clear();

    return Result.success(store.steps.elementAtOrNull(store.waitedStep));
  }

  @override
  Future<Result<bool>> notePlayed(int note) async {
    final step = store.steps.elementAtOrNull(store.waitedStep);

    if (step == null) {
      return const Result.success(false);
    }

    if (step.notes.contains(note) == false) {
      return const Result.success(false);
    }

    store.struckNotes.add(note);

    final isDone = switch (store.hands) {
      PlayAlongHandsEnum.both => store.struckNotes.length == step.notes.length,
      PlayAlongHandsEnum.either => [step.right, step.left].any(
        (hand) => hand.isNotEmpty && store.struckNotes.containsAll(hand),
      ),
      PlayAlongHandsEnum.right ||
      PlayAlongHandsEnum.left => store.struckNotes.length == step.notes.length,
    };

    if (isDone == false) {
      return const Result.success(false);
    }

    store.waitedStep++;
    store.struckNotes.clear();

    return const Result.success(true);
  }

  @override
  Future<Result<PlayAlongStepEntity?>> startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  }) async {
    final startResult = await start(
      song,
      parts: parts,
      hands: hands,
      fromQuarters: fromQuarters,
      untilQuarters: untilQuarters,
    );

    if (startResult.isFailure) {
      return Result.failure(startResult.failure);
    }

    store.judgedNotes.clear();

    store.heldNotes.clear();
    store.restruckNotes = 0;
    store.notesHeldByPedal.clear();
    store.firstUnjudgedStep = store.waitedStep;
    store.firstDueStep = store.waitedStep;
    store.noteEnds = PlayAlongNoteModel.endsByNote(
      PlayAlongNoteModel.fromScore(song.score, parts: parts),
      hands,
    );

    return Result.success(store.steps.elementAtOrNull(store.waitedStep));
  }

  @override
  Future<Result<int>> countLiveNotes() async => Result.success(
    store.steps
        .skip(store.waitedStep)
        .fold<int>(0, (count, step) => count + step.notes.length),
  );

  @override
  Future<Result<double?>> strike(
    int note, {
    required double quarters,
    required double window,
  }) async {
    double? start;

    for (var i = store.firstUnjudgedStep; i < store.steps.length; i++) {
      final step = store.steps[i];

      if (step.quarters > quarters + window) {
        break;
      }

      final noteStart = NoteStartRecord(start: step.quarters, note: note);

      final hasNothingToJudge =
          step.notes.contains(note) == false ||
          store.judgedNotes.contains(noteStart);

      if (hasNothingToJudge) {
        continue;
      }

      if (step.quarters >= quarters - window) {
        start = step.quarters;

        break;
      }

      if (quarters < store.endOf(noteStart)) {
        start = step.quarters;
      }
    }

    if (start == null) {
      return const Result.success(null);
    }

    final struckKey = NoteStartRecord(start: start, note: note);

    store.judgedNotes.add(struckKey);
    store.notesHeldByPedal.remove(note);

    if (store.heldNotes.containsKey(note)) {
      store.restruckNotes++;
    }

    store.heldNotes[note] = HeldNoteModel(
      start: start,
      end: store.endOf(struckKey),
    );

    return Result.success(quarters - start);
  }

  @override
  Future<Result<List<NoteHoldEntity>>> release(
    int note, {
    required double quarters,
    required double window,
  }) async {
    if (store.isPedalDown) {
      if (store.heldNotes.containsKey(note)) {
        store.notesHeldByPedal.add(note);
      }

      return const Result.success([]);
    }

    return Result.success([
      ?store.heldNotes
          .remove(note)
          ?.letGoAt(
            quarters,
            window: window,
            freeGap: freeGap,
          ),
    ]);
  }

  @override
  Future<Result<List<NoteHoldEntity>>> pedal({
    required bool isPressed,
    required double quarters,
    required double window,
  }) async {
    store.isPedalDown = isPressed;

    if (isPressed) {
      return const Result.success([]);
    }

    final releasedNotes = [...store.notesHeldByPedal];

    store.notesHeldByPedal.clear();

    return Result.success([
      for (final note in releasedNotes)
        ?store.heldNotes
            .remove(note)
            ?.letGoAt(
              quarters,
              window: window,
              freeGap: freeGap,
            ),
    ]);
  }

  @override
  Future<Result<List<NoteHoldEntity>>> heldPastEnd(
    double quarters, {
    required double window,
  }) async {
    final notesDone = <int>[];

    for (final heldNote in store.heldNotes.entries) {
      final note = heldNote.key;
      final held = heldNote.value;

      final latestEnd =
          held.end + held.endMargin(window: window, freeGap: freeGap);

      if (quarters > latestEnd + 1e-6) {
        notesDone.add(note);
      }
    }

    final restruckNotes = store.restruckNotes;

    store.restruckNotes = 0;

    return Result.success([
      for (var i = 0; i < restruckNotes; i++) const NoteHoldEntity(),

      for (final note in notesDone)
        ?store.heldNotes
            .remove(note)
            ?.letGoAt(
              store.isPedalDown ? double.infinity : quarters,
              window: window,
              freeGap: freeGap,
            ),
    ]);
  }

  @override
  Future<Result<List<NoteStartRecord>>> pass(
    double quarters, {
    required double window,
  }) async {
    final missed = <NoteStartRecord>[];

    while (store.firstDueStep < store.steps.length) {
      final dueStep = store.steps[store.firstDueStep];
      final hasWindowPassed = dueStep.quarters + window < quarters;

      if (hasWindowPassed == false) {
        break;
      }

      store.firstDueStep++;
    }

    for (var i = store.firstUnjudgedStep; i < store.firstDueStep; i++) {
      for (final note in store.steps[i].notes) {
        final noteStart = NoteStartRecord(
          start: store.steps[i].quarters,
          note: note,
        );

        final hasEnded = store.endOf(noteStart) < quarters;

        if (hasEnded == false) {
          continue;
        }

        final isNewlyJudged = store.judgedNotes.add(noteStart);

        if (isNewlyJudged) {
          missed.add(noteStart);
        }
      }
    }

    while (store.firstUnjudgedStep < store.firstDueStep) {
      final isStepJudged = store.isJudged(
        store.steps[store.firstUnjudgedStep],
      );

      if (isStepJudged == false) {
        break;
      }

      store.firstUnjudgedStep++;
    }

    return Result.success(missed);
  }

  @override
  Future<Result<PlayAlongStepEntity?>> upcoming() async {
    for (var i = store.firstDueStep; i < store.steps.length; i++) {
      if (store.isJudged(store.steps[i]) == false) {
        return Result.success(store.steps[i]);
      }
    }

    return const Result.success(null);
  }

  @override
  Future<Result<PlayAlongStepEntity?>> waitedStep() async =>
      Result.success(store.steps.elementAtOrNull(store.waitedStep));

  @override
  Future<Result<void>> stop() async {
    store.steps = const [];

    store.waitedStep = 0;

    store.struckNotes.clear();

    store.judgedNotes.clear();
    store.firstUnjudgedStep = 0;
    store.firstDueStep = 0;

    return const Result.success();
  }
}
