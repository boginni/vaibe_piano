import 'dart:math' as math;

import '../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/repositories/play_along_repository.dart';
import '../dto/models/held_note_model.dart';
import '../dto/models/play_along_note_model.dart';
import '../dto/models/play_along_step_model.dart';
import '../stores/play_along_progress_store.dart';

class PlayAlongRepositoryImpl implements PlayAlongRepository {
  const PlayAlongRepositoryImpl({required this.store, this.allowedLift = 0.5});

  final PlayAlongProgressStore store;

  // How early a note may be let go, in quarter notes, and still count as held.
  final double allowedLift;

  @override
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) {
    store.steps = PlayAlongStepModel.ofHands(
      [
        for (final step in PlayAlongStepModel.fromScore(
          song.score,
          parts: parts,
        ))
          if (until == null || step.quarters < until) step,
      ],
      hands,
    );
    store.hands = hands;
    store.waitedStep = store.steps.indexWhere((step) => step.quarters >= from);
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
    if (step == null || !step.notes.contains(note)) {
      return;
    }
    store.struckNotes.add(note);
    final done = switch (store.hands) {
      PlayAlongHandsEnum.both => store.struckNotes.length == step.notes.length,
      PlayAlongHandsEnum.either => [step.right, step.left].any(
        (hand) => hand.isNotEmpty && store.struckNotes.containsAll(hand),
      ),
      PlayAlongHandsEnum.right ||
      PlayAlongHandsEnum.left => store.struckNotes.length == step.notes.length,
    };
    if (!done) {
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
    required double from,
    double? until,
  }) {
    start(
      song,
      parts: parts,
      hands: hands,
      from: from,
      until: until,
      onStep: (_) {},
    );
    store.onStep = null;
    store.judgedNotes.clear();
    store.heldNotes.clear();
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
  double? strike(int note, {required double at, required double window}) {
    double? start;
    for (var i = store.firstUnjudgedStep; i < store.steps.length; i++) {
      final step = store.steps[i];
      if (step.quarters > at + window) {
        break;
      }
      final key = (step.quarters, note);
      if (!step.notes.contains(note) || store.judgedNotes.contains(key)) {
        continue;
      }
      if (step.quarters >= at - window) {
        start = step.quarters;
        break;
      }
      if (at < store.endOf(key)) {
        start = step.quarters;
      }
    }
    if (start == null) {
      return null;
    }
    final struck = (start, note);
    store.judgedNotes.add(struck);
    store.notesHeldByPedal.remove(note);
    store.heldNotes[note] = HeldNoteModel(
      start: start,
      end: store.endOf(struck),
    );
    return at - start;
  }

  @override
  List<double> release(
    int note, {
    required double at,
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
          ?.shareLetGoEarly(
            at: at,
            window: window,
            allowedLift: allowedLift,
          ),
    ];
  }

  @override
  List<double> pedal({
    required bool pressed,
    required double at,
    required double window,
  }) {
    store.isPedalDown = pressed;
    if (pressed) {
      return const [];
    }
    final released = [...store.notesHeldByPedal];
    store.notesHeldByPedal.clear();
    return [
      for (final note in released)
        ?store.heldNotes
            .remove(note)
            ?.shareLetGoEarly(
              at: at,
              window: window,
              allowedLift: allowedLift,
            ),
    ];
  }

  @override
  List<(double, int)> pass(double at, {required double window}) {
    final missed = <(double, int)>[];
    while (store.firstDueStep < store.steps.length &&
        store.steps[store.firstDueStep].quarters + window < at) {
      store.firstDueStep++;
    }
    for (var i = store.firstUnjudgedStep; i < store.firstDueStep; i++) {
      for (final note in store.steps[i].notes) {
        final key = (store.steps[i].quarters, note);
        if (store.endOf(key) < at && store.judgedNotes.add(key)) {
          missed.add(key);
        }
      }
    }
    while (store.firstUnjudgedStep < store.firstDueStep &&
        store.isJudged(store.steps[store.firstUnjudgedStep])) {
      store.firstUnjudgedStep++;
    }
    return missed;
  }

  @override
  int primaryPitch(
    List<double> pitches, {
    required Set<int> expected,
    double? recent,
  }) {
    final targets = [for (final note in expected) note.toDouble(), ?recent];
    if (targets.isEmpty || pitches.length < 2) {
      return 0;
    }
    var best = 0;
    var nearest = double.infinity;
    for (final (i, pitch) in pitches.indexed) {
      var distance = double.infinity;
      for (final target in targets) {
        distance = math.min(distance, (pitch - target).abs());
      }
      if (distance < nearest) {
        best = i;
        nearest = distance;
      }
    }
    return best;
  }

  @override
  PlayAlongStepEntity? upcoming() {
    for (var i = store.firstDueStep; i < store.steps.length; i++) {
      if (!store.isJudged(store.steps[i])) {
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
