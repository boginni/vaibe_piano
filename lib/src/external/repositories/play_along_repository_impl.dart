import 'dart:math' as math;

import '../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/repositories/play_along_repository.dart';
import '../dto/models/play_along_note_model.dart';
import '../dto/models/play_along_step_model.dart';

class PlayAlongRepositoryImpl implements PlayAlongRepository {
  List<PlayAlongStepEntity> _steps = const [];
  int _next = 0;
  final Set<int> _struck = {};
  PlayAlongHandsEnum _hands = PlayAlongHandsEnum.both;
  void Function(PlayAlongStepEntity? step)? _onStep;

  final Set<(double, int)> _judged = {};
  int _passed = 0;

  // The first step whose window hasn't gone by. Those before it, from
  // _passed on, have notes that still last and can be played late.
  int _due = 0;

  // When each note ends, by when it starts and its key.
  Map<(double, int), double> _ends = const {};

  // The notes played and still sounding, with when they start and
  // end, and those only the pedal holds.
  final Map<int, (double, double)> _holding = {};
  final Set<int> _pedalled = {};
  bool _pedalDown = false;

  static const _sameTime = 1e-6;

  // Let go this much early, in quarter notes, a note is still held: players
  // lift to reach the next one. Never more than half of it, as a staccato is.
  static const _lift = 0.5;

  @override
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  }) {
    _steps = _forHands(
      [
        for (final step in PlayAlongStepModel.fromScore(
          song.score,
          parts: parts,
        ))
          if (until == null || step.quarters < until) step,
      ],
      hands,
    );
    _hands = hands;
    _next = _steps.indexWhere((step) => step.quarters >= from);
    if (_next < 0) {
      _next = _steps.length;
    }
    _struck.clear();
    _onStep = onStep;
    onStep(_steps.elementAtOrNull(_next));
  }

  @override
  void notePlayed(int note) {
    final step = _steps.elementAtOrNull(_next);
    if (step == null || !step.notes.contains(note)) {
      return;
    }
    _struck.add(note);
    final done = switch (_hands) {
      PlayAlongHandsEnum.both => _struck.length == step.notes.length,
      PlayAlongHandsEnum.either => [step.right, step.left].any(
        (hand) => hand.isNotEmpty && _struck.containsAll(hand),
      ),
      PlayAlongHandsEnum.right ||
      PlayAlongHandsEnum.left => _struck.length == step.notes.length,
    };
    if (!done) {
      return;
    }
    _next++;
    _struck.clear();
    _onStep?.call(_steps.elementAtOrNull(_next));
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
    _onStep = null;
    _judged.clear();
    _holding.clear();
    _pedalled.clear();
    _passed = _next;
    _due = _next;
    _ends = _endsOf(notesOf(song, parts: parts), hands);
    return _steps.elementAtOrNull(_next);
  }

  @override
  double? strike(int note, {required double at, required double window}) {
    double? late;
    for (var i = _passed; i < _steps.length; i++) {
      final step = _steps[i];
      if (step.quarters > at + window) {
        break;
      }
      final key = (step.quarters, note);
      if (!step.notes.contains(note) || _judged.contains(key)) {
        continue;
      }
      if (step.quarters >= at - window) {
        return _play(key, at);
      }
      if (at < _endOf(key)) {
        late = step.quarters;
      }
    }
    return late == null ? null : _play((late, note), at);
  }

  double _play((double, int) key, double at) {
    final (start, note) = key;
    _judged.add(key);
    _pedalled.remove(note);
    _holding[note] = (start, _endOf(key));
    return at - start;
  }

  double _endOf((double, int) key) => _ends[key] ?? key.$1;

  // A key struck again must be let go before: its note ends there at most.
  static Map<(double, int), double> _endsOf(
    List<PlayAlongNoteEntity> notes,
    PlayAlongHandsEnum hands,
  ) {
    final ends = <(double, int), double>{};
    final next = <int, double>{};
    for (final n in notes.reversed) {
      if ((hands == PlayAlongHandsEnum.right && !n.right) ||
          (hands == PlayAlongHandsEnum.left && !n.left)) {
        continue;
      }
      final key = (n.start, n.note);
      final again = next[n.note];
      ends[key] = math.max(
        ends[key] ?? 0,
        again != null && again > n.start + _sameTime
            ? math.min(n.end, again)
            : n.end,
      );
      next[n.note] = n.start;
    }
    return ends;
  }

  @override
  List<double> release(
    int note, {
    required double at,
    required double window,
  }) {
    if (_pedalDown) {
      if (_holding.containsKey(note)) {
        _pedalled.add(note);
      }
      return const [];
    }
    return [?_letGo(note, at: at, window: window)];
  }

  @override
  List<double> pedal({
    required bool pressed,
    required double at,
    required double window,
  }) {
    _pedalDown = pressed;
    if (pressed) {
      return const [];
    }
    final released = [..._pedalled];
    _pedalled.clear();
    return [
      for (final note in released) ?_letGo(note, at: at, window: window),
    ];
  }

  double? _letGo(int note, {required double at, required double window}) {
    final held = _holding.remove(note);
    if (held == null) {
      return null;
    }
    final (start, end) = held;
    final length = end - start;
    final needed = length - math.max(window, math.min(_lift, length / 2));
    if (needed <= 0 || at - start >= needed - _sameTime) {
      return null;
    }
    return (1 - (at - start) / needed).clamp(0, 1).toDouble();
  }

  @override
  List<(double, int)> pass(double at, {required double window}) {
    final missed = <(double, int)>[];
    while (_due < _steps.length && _steps[_due].quarters + window < at) {
      _due++;
    }
    for (var i = _passed; i < _due; i++) {
      for (final note in _steps[i].notes) {
        final key = (_steps[i].quarters, note);
        if (_endOf(key) < at && _judged.add(key)) {
          missed.add(key);
        }
      }
    }
    while (_passed < _due && _isJudged(_steps[_passed])) {
      _passed++;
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
    for (var i = _due; i < _steps.length; i++) {
      if (!_isJudged(_steps[i])) {
        return _steps[i];
      }
    }
    return null;
  }

  bool _isJudged(PlayAlongStepEntity step) =>
      step.notes.every((n) => _judged.contains((step.quarters, n)));

  static List<PlayAlongStepEntity> _forHands(
    List<PlayAlongStepEntity> steps,
    PlayAlongHandsEnum hands,
  ) => switch (hands) {
    PlayAlongHandsEnum.both || PlayAlongHandsEnum.either => steps,
    PlayAlongHandsEnum.right || PlayAlongHandsEnum.left => [
      for (final step in steps)
        if (_hand(step, hands).isNotEmpty)
          PlayAlongStepEntity(
            quarters: step.quarters,
            notes: _hand(step, hands),
            fingers: step.fingers,
          ),
    ],
  };

  static Set<int> _hand(PlayAlongStepEntity step, PlayAlongHandsEnum hands) =>
      hands == PlayAlongHandsEnum.right ? step.right : step.left;

  @override
  void stop() {
    _steps = const [];
    _next = 0;
    _struck.clear();
    _onStep = null;
    _judged.clear();
    _passed = 0;
    _due = 0;
  }

  @override
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  }) => PlayAlongNoteModel.fromScore(song.score, parts: parts);
}
