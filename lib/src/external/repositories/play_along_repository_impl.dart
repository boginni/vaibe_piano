import 'dart:math' as math;

import '../../domain/dto/entities/play_along/note_hold_entity.dart';
import '../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../domain/dto/entities/play_along/play_along_note_entity.dart';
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
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) {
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
    store.onStep = onStep;
    onStep(store.steps.elementAtOrNull(store.waitedStep));
  }

  @override
  void notePlayed(int note) {
    final step = store.steps.elementAtOrNull(store.waitedStep);

    if (step == null) {
      return;
    }

    if (step.notes.contains(note) == false) {
      return;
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
      return;
    }

    store.waitedStep++;
    store.struckNotes.clear();
    store.onStep?.call(store.steps.elementAtOrNull(store.waitedStep));
  }

  @override
  PlayAlongStepEntity? startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  }) {
    start(
      song,
      parts: parts,
      hands: hands,
      fromQuarters: fromQuarters,
      untilQuarters: untilQuarters,
      onStep: (_) {},
    );

    store.onStep = null;

    store.judgedNotes.clear();

    store.heldNotes.clear();
    store.restruckNotes = 0;
    store.notesHeldByPedal.clear();
    store.firstUnjudgedStep = store.waitedStep;
    store.firstDueStep = store.waitedStep;
    store.noteEnds = PlayAlongNoteModel.endsByNote(
      notesOf(song, parts: parts),
      hands,
    );

    return store.steps.elementAtOrNull(store.waitedStep);
  }

  @override
  int countLiveNotes() => store.steps
      .skip(store.waitedStep)
      .fold(0, (count, step) => count + step.notes.length);

  @override
  double? strike(int note, {required double quarters, required double window}) {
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
      return null;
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

    return quarters - start;
  }

  @override
  List<NoteHoldEntity> release(
    int note, {
    required double quarters,
    required double window,
  }) {
    if (store.isPedalDown) {
      if (store.heldNotes.containsKey(note)) {
        store.notesHeldByPedal.add(note);
      }

      return const [];
    }

    return [
      ?store.heldNotes
          .remove(note)
          ?.letGoAt(
            quarters,
            window: window,
            freeGap: freeGap,
          ),
    ];
  }

  @override
  List<NoteHoldEntity> pedal({
    required bool isPressed,
    required double quarters,
    required double window,
  }) {
    store.isPedalDown = isPressed;

    if (isPressed) {
      return const [];
    }

    final releasedNotes = [...store.notesHeldByPedal];

    store.notesHeldByPedal.clear();

    return [
      for (final note in releasedNotes)
        ?store.heldNotes
            .remove(note)
            ?.letGoAt(
              quarters,
              window: window,
              freeGap: freeGap,
            ),
    ];
  }

  @override
  List<NoteHoldEntity> heldPastEnd(double quarters, {required double window}) {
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

    return [
      for (var i = 0; i < restruckNotes; i++) const NoteHoldEntity(),

      for (final note in notesDone)
        ?store.heldNotes
            .remove(note)
            ?.letGoAt(
              store.isPedalDown ? double.infinity : quarters,
              window: window,
              freeGap: freeGap,
            ),
    ];
  }

  @override
  List<NoteStartRecord> pass(double quarters, {required double window}) {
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

    return missed;
  }

  @override
  int primaryPitch(
    List<double> pitches, {
    required Set<int> expectedNotes,
    double? recentPitch,
  }) {
    final targets = [
      for (final note in expectedNotes) note.toDouble(),
      ?recentPitch,
    ];

    if (targets.isEmpty || pitches.length < 2) {
      return 0;
    }

    var bestIndex = 0;

    var nearestDistance = double.infinity;

    for (var i = 0; i < pitches.length; i++) {
      var distance = double.infinity;

      for (final target in targets) {
        distance = math.min(distance, (pitches[i] - target).abs());
      }

      if (distance < nearestDistance) {
        bestIndex = i;
        nearestDistance = distance;
      }
    }

    return bestIndex;
  }

  @override
  PlayAlongStepEntity? upcoming() {
    for (var i = store.firstDueStep; i < store.steps.length; i++) {
      if (store.isJudged(store.steps[i]) == false) {
        return store.steps[i];
      }
    }

    return null;
  }

  @override
  void stop() {
    store.steps = const [];

    store.waitedStep = 0;

    store.struckNotes.clear();

    store.onStep = null;
    store.judgedNotes.clear();
    store.firstUnjudgedStep = 0;
    store.firstDueStep = 0;
  }

  @override
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  }) => PlayAlongNoteModel.fromScore(song.score, parts: parts);
}
