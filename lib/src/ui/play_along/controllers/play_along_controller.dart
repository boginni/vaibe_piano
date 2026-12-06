import 'dart:async';
import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/note_naming.dart';
import '../../../domain/dto/entities/fingering_request_mode.dart';
import '../../../domain/dto/entities/fingering_paste_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along_hands.dart';
import '../../../domain/dto/entities/play_along_note_entity.dart';
import '../../../domain/dto/entities/play_along_step_entity.dart';
import '../../../domain/dto/entities/selection_export.dart';
import '../../../domain/dto/entities/sheet_selection_entity.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../../../domain/dto/entities/song_place_entity.dart';
import '../../../domain/repositories/fingering_repository.dart';
import '../../../domain/repositories/play_along_repository.dart';
import '../../../domain/repositories/selection_export_repository.dart';
import '../../../domain/repositories/song_place_repository.dart';
import '../../../domain/repositories/song_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_recent_store.dart';
import 'play_along_store.dart';
import 'play_along_view_store.dart';

class PlayAlongController {
  const PlayAlongController(
    this.songRepository,
    this.playAlongRepository,
    this.selectionExportRepository,
    this.fingeringRepository,
    this.songPlaceRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.recentStore,
    required this.scoreView,
  });

  final SongRepository songRepository;
  final PlayAlongRepository playAlongRepository;
  final SelectionExportRepository selectionExportRepository;
  final FingeringRepository fingeringRepository;
  final SongPlaceRepository songPlaceRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongRecentStore recentStore;
  final ScoreViewController scoreView;

  static const listeningVelocity = 0.7;

  // The note names come in the app's language, from the page.
  Future<void> init({
    List<String>? letterNames,
    List<String>? solfegeNames,
  }) async {
    _updateView(
      (s) => s.copyWith(letterNames: letterNames, solfegeNames: solfegeNames),
    );
    await _showRecent();
    // Practice goes on with the song played last, where it was left.
    final last = recentStore.songs.firstOrNull;
    if (last != null && store.state is PlayAlongStoreInitialState) {
      await load(last.path);
    }
  }

  void setNoteNames(bool on) => _updateView((s) => s.copyWith(noteNames: on));

  void setFingering(bool on) => _updateView((s) => s.copyWith(fingering: on));

  // The hands whose staves are shown (right, left); at least one stays.
  void showHands(Set<PlayAlongHands> shown) {
    if (shown.isEmpty) {
      return;
    }
    _updateView(
      (s) => s.copyWith(
        hiddenHands: {PlayAlongHands.right, PlayAlongHands.left}.difference(
          shown,
        ),
      ),
    );
  }

  void setHorizontal(bool on) => _updateView((s) => s.copyWith(horizontal: on));

  void setFingeringExplanation(bool on) =>
      _updateView((s) => s.copyWith(fingeringExplanation: on));

  // A request for the fingering of the loop (the whole song without one),
  // your parts, the hand practised (both without one), onto the clipboard.
  Future<void> askFingering(FingeringRequestMode mode) async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final hands = viewStore.state.hands;
    final result = await fingeringRepository.request(
      state.path,
      state.song,
      SheetSelectionEntity(
        from: state.from,
        until: state.until,
        parts: state.parts,
      ),
      right: hands != PlayAlongHands.left,
      left: hands != PlayAlongHands.right,
      mode: mode,
      explain: viewStore.state.fingeringExplanation,
    );
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  // The lines the last answer got wrong, asked again in safe mode.
  Future<void> copyFingeringRetry() async {
    final result = await fingeringRepository.retry();
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void setNaming(NoteNaming naming) =>
      _updateView((s) => s.copyWith(naming: naming));

  void setSpeed(double speed) {
    _updateView((s) => s.copyWith(speed: speed));
    cursor.update(speed: speed);
  }

  // The song's tempo at the chosen speed, in whole BPM; null with no song.
  int? get bpm => switch (store.state) {
    PlayAlongStoreReadyState(:final song) => song.timing.bpmAt(
      viewStore.state.speed,
    ),
    _ => null,
  };

  void zoomIn() => _updateView((s) => s.copyWith(zoomIndex: s.zoomIndex + 1));

  void zoomOut() => _updateView((s) => s.copyWith(zoomIndex: s.zoomIndex - 1));

  void resetZoom() => _updateView(
    (s) => s.copyWith(zoomIndex: PlayAlongViewStoreState.defaultZoomIndex),
  );

  // `label` names the files offered in the file dialog.
  Future<void> open({required String label}) async {
    final picked = await songRepository.pick(label: label);
    if (picked.isFailure) {
      store.state = PlayAlongStoreState.failure(picked.failure);
      picked.failure.throwError();
    }
    final path = picked.success;
    if (path != null) {
      await load(path);
    }
  }

  Future<void> forget(String path) async {
    final result = await songRepository.forget(path);
    if (result.isFailure) {
      result.failure.throwError();
    }
    await _showRecent();
  }

  Future<void> load(String path) async {
    await keepPlace();
    stop();
    store.state = PlayAlongStoreState.loading();

    final result = await songRepository.load(path);
    // Loading remembers the song, or forgets it when its file is gone.
    await _showRecent();
    if (result.isFailure) {
      store.state = PlayAlongStoreState.failure(result.failure);
      result.failure.throwError();
    }

    // The song shows without its fingering when that can't be read.
    final fingered = await fingeringRepository.apply(path, result.success);
    final song = fingered.isFailure ? result.success : fingered.success;
    // Where its practice was left, and how it was shown, when it was; from
    // the start otherwise.
    final placed = await songPlaceRepository.read(path);
    final place = placed.isFailure ? null : placed.success;
    if (place != null) {
      viewStore.state = viewStore.state.copyWith(
        hands: place.hands,
        speed: place.speed,
        noteNames: place.noteNames,
        naming: place.naming,
        zoomIndex: PlayAlongViewStoreState.zoomIndexOf(place.zoom),
        horizontal: place.horizontal,
        hiddenHands: {
          if (place.rightHandHidden) PlayAlongHands.right,
          if (place.leftHandHidden) PlayAlongHands.left,
        },
      );
    }
    scoreView.load(
      song.score,
      song.timing,
      options: _scoreOptions(viewStore.state, song.score),
    );
    final kept = {...?place?.parts}
      ..retainAll(song.parts.where(song.isPitched));
    final parts = kept.isEmpty ? _yours(song) : kept;
    final ready = PlayAlongStoreState.ready(
      path: path,
      song: song,
      parts: parts,
      notes: playAlongRepository.notesOf(song, parts: parts),
    ) as PlayAlongStoreReadyState;
    store.state = place == null
        ? ready
        : ready.copyWith(
            loopStart: place.loopStart,
            loopEnd: place.loopEnd,
            savedPlace: place,
          );
    final at = place?.quarters ?? 0;
    startFrom(at < ready.end ? at : 0);
    if (fingered.isFailure) {
      fingered.failure.throwError();
    }
    if (placed.isFailure) {
      placed.failure.throwError();
    }
  }

  // Keeps where practice of the open song is: the step waited on (where
  // listening is), the loop, the parts, the hands, the speed, the note names,
  // the zoom, one line or many, and the hidden clefs. Before the song closes, another opens or the app quits.
  Future<void> keepPlace() async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final place = _place(state);
    store.state = state.copyWith(savedPlace: place);
    final result = await songPlaceRepository.save(state.path, place);
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  SongPlaceEntity _place(PlayAlongStoreReadyState state) => SongPlaceEntity(
    quarters: state.listening
        ? cursor.quarters
        : state.step?.quarters ?? state.from,
    loopStart: state.loopStart,
    loopEnd: state.loopEnd,
    parts: state.parts,
    hands: viewStore.state.hands,
    speed: viewStore.state.speed,
    noteNames: viewStore.state.noteNames,
    naming: viewStore.state.naming,
    zoom: viewStore.state.zoom,
    horizontal: viewStore.state.horizontal,
    rightHandHidden: viewStore.state.hiddenHands.contains(PlayAlongHands.right),
    leftHandHidden: viewStore.state.hiddenHands.contains(PlayAlongHands.left),
  );

  // Once a frame, off the notes' path: the place is kept as practice moves
  // on to another bar, or the loop or the parts change (and exactly, by
  // keepPlace, when the song closes).
  void _keepWhenMoved(PlayAlongStoreReadyState state) {
    final saved = state.savedPlace;
    final place = _place(state);
    final beats = state.song.score.beatsPerBar;
    int bar(double quarters) => (quarters / beats + 1e-6).floor();
    if (saved != null &&
        saved.loopStart == place.loopStart &&
        saved.loopEnd == place.loopEnd &&
        saved.parts.length == place.parts.length &&
        saved.parts.containsAll(place.parts) &&
        saved.hands == place.hands &&
        saved.speed == place.speed &&
        saved.noteNames == place.noteNames &&
        saved.naming == place.naming &&
        saved.zoom == place.zoom &&
        saved.horizontal == place.horizontal &&
        saved.rightHandHidden == place.rightHandHidden &&
        saved.leftHandHidden == place.leftHandHidden &&
        bar(saved.quarters) == bar(place.quarters)) {
      return;
    }
    unawaited(keepPlace());
  }

  // A chat assistant's answer to the last fingering request, from the
  // clipboard: the lines that fit go onto the song and are kept.
  Future<FingeringPasteEntity?> pasteFingering() async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return null;
    }
    final result = await fingeringRepository.paste(state.path, state.song);
    if (result.isFailure) {
      result.failure.throwError();
    }
    _showSong(result.success.song);
    return result.success;
  }

  Future<void> clearFingering() async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final result = await fingeringRepository.clear(state.path, state.song);
    if (result.isFailure) {
      result.failure.throwError();
    }
    _showSong(result.success);
  }

  // The same song drawn anew (with other fingering), waiting where it was.
  void _showSong(SongEntity song) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    scoreView.load(
      song.score,
      song.timing,
      options: _scoreOptions(viewStore.state, song.score),
    );
    store.state = state.copyWith(song: song);
    if (!state.listening) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  // Anywhere, also outside the loop: playing goes back to the loop's start
  // where it stops (see _stop).
  void startFrom(double quarters) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    if (state.listening) {
      cursor.update(
        quarters: quarters,
        until: _stop(state, quarters),
        playing: true,
      );
      return;
    }
    store.state = state.copyWith(step: null);
    cursor.update(
      timing: state.song.timing,
      quarters: quarters,
      until: quarters,
      playing: true,
      speed: viewStore.state.speed,
    );
    playAlongRepository.start(
      state.song,
      parts: state.parts,
      hands: viewStore.state.hands,
      from: quarters,
      until: _stop(state, quarters),
      onStep: _reach,
    );
  }

  void startOver() {
    final state = store.state;
    if (state is PlayAlongStoreReadyState) {
      startFrom(state.from);
    }
  }

  // The loop starts at the note at the cursor (tap one on the sheet), and
  // plays from there.
  void setLoopStart() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final start = _noteAt(state);
    final end = state.loopEnd;
    store.state = state.copyWith(
      loopStart: start,
      loopEnd: end != null && end >= start ? end : null,
    );
    startFrom(start);
  }

  // The loop ends with the note at the cursor, and plays from its start.
  // Set before the start, the two swap.
  void setLoopEnd() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final note = _noteAt(state);
    final start = state.from;
    store.state = note < start
        ? state.copyWith(loopStart: note, loopEnd: start)
        : state.copyWith(loopStart: start, loopEnd: note);
    startOver();
  }

  // The loop (the whole song when there is none), your parts only, onto the
  // clipboard as `export`.
  Future<void> exportLoop(SelectionExport export) async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final result = await selectionExportRepository.copy(
      state.song,
      SheetSelectionEntity(
        from: state.from,
        until: state.until,
        parts: state.parts,
      ),
      export: export,
    );
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  // The song plays through again, from where the cursor is.
  void clearLoop() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    store.state = state.copyWith(loopStart: null, loopEnd: null);
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  // With one hand practised, the song plays the other.
  void setOtherHand(bool on) => _updateView((s) => s.copyWith(otherHand: on));

  void seek(Duration at) {
    final timing = cursor.timing;
    if (timing != null) {
      startFrom(math.max(0, timing.quartersAt(at.inMicroseconds / 1e6)));
    }
  }

  void togglePart(String part) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final parts = {...state.parts};
    if (!parts.remove(part)) {
      parts.add(part);
    }
    store.state = state.copyWith(
      parts: parts,
      notes: playAlongRepository.notesOf(state.song, parts: parts),
    );
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  // From the step waiting now on.
  void setHands(PlayAlongHands hands) {
    _updateView((s) => s.copyWith(hands: hands));
    final state = store.state;
    if (state is PlayAlongStoreReadyState && !state.listening) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  // On the piano's hot path, after the sound. Restarting on mistakes, a
  // note that isn't the step's is held as wrong until it is let go.
  void notePlayed(int note) {
    final state = store.state;
    if (viewStore.state.restartOnMistakes &&
        state is PlayAlongStoreReadyState &&
        !state.listening &&
        state.step != null &&
        !state.step!.notes.contains(note) &&
        !state.justPlayed.contains(note)) {
      store.state = state.copyWith(wrongNotes: {...state.wrongNotes, note});
      return;
    }
    playAlongRepository.notePlayed(note);
  }

  // On the piano's hot path, after the sound: letting go of the last wrong
  // note held goes back (see _restart).
  void noteReleased(int note) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState ||
        !state.wrongNotes.contains(note)) {
      return;
    }
    final wrong = {...state.wrongNotes}..remove(note);
    store.state = state.copyWith(wrongNotes: wrong);
    if (wrong.isEmpty) {
      _restart();
    }
  }

  void setRestartOnMistakes(bool on) {
    _updateView((s) => s.copyWith(restartOnMistakes: on));
    final state = store.state;
    if (!on && state is PlayAlongStoreReadyState) {
      store.state = state.copyWith(wrongNotes: const {});
    }
  }

  // To the loop's start, or without a loop, the start of the bar the
  // mistake was in.
  void _restart() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    if (state.loopStart != null || state.loopEnd != null) {
      startFrom(state.from);
      return;
    }
    final beats = state.song.score.beatsPerBar;
    final at = state.step?.quarters ?? cursor.quarters;
    startFrom(((at + 1e-6) / beats).floor() * beats.toDouble());
  }

  // The song plays its parts from the cursor, through the piano: advance
  // returns the notes to play.
  void listen() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState || state.listening) {
      return;
    }
    playAlongRepository.stop();
    store.state = state.copyWith(listening: true, step: null);
    cursor.update(until: _stop(state, cursor.quarters), playing: true);
  }

  // Back to waiting, from where the cursor is. Returns the notes to let go.
  List<MidiEvent> stopListening() {
    final released = _releaseHeard();
    final state = store.state;
    if (state is PlayAlongStoreReadyState && state.listening) {
      store.state = state.copyWith(listening: false);
      startFrom(cursor.quarters);
    }
    return released;
  }

  List<MidiEvent> toggleListening() {
    final state = store.state;
    if (state is PlayAlongStoreReadyState && state.listening) {
      return stopListening();
    }
    listen();
    return const [];
  }

  // Called every frame: the cursor runs at the song's tempo, up to the step
  // waiting to be played, and back to the loop's start at its end. While
  // listening, or playing the other hand, it returns the notes to play and
  // let go on the way.
  List<MidiEvent> advance(Duration by) {
    final timing = cursor.timing;
    final state = store.state;
    if (timing == null || state is! PlayAlongStoreReadyState) {
      return const [];
    }
    _keepWhenMoved(state);
    final heard = _heard(state);
    final events = <MidiEvent>[];
    _letGo(events, cursor.quarters, all: heard == null);
    if (!cursor.moving) {
      return events;
    }

    final from = cursor.quarters;
    final to = math.min(
      cursor.until,
      from + by.inMicroseconds / 1e6 * timing.bpm / 60 * cursor.speed,
    );
    _letGo(events, to);
    if (heard != null) {
      for (final n in state.notes) {
        if (n.start >= to) {
          break;
        }
        if (n.start < from || !heard(n)) {
          continue;
        }
        if (cursor.heard.containsKey(n.note)) {
          events.add(NoteOff(n.note));
        }
        events.add(NoteOn(n.note, listeningVelocity));
        cursor.heard[n.note] = (n.start, n.end);
      }
    }
    cursor.update(quarters: to);

    if (to < _stop(state, from)) {
      return events;
    }
    if (state.listening) {
      events.addAll(_releaseHeard());
      if (state.loopEnd == null) {
        store.state = state.copyWith(listening: false);
      }
      startFrom(state.from);
    } else if (state.loopEnd != null && state.step == null) {
      startFrom(state.from);
    }
    return events;
  }

  // Lets go of the notes heard that have ended at `quarters`, or that a
  // jump left behind; of all of them with `all`.
  void _letGo(List<MidiEvent> events, double quarters, {bool all = false}) =>
      cursor.heard.removeWhere((note, span) {
        final over = all || quarters >= span.$2 || quarters < span.$1;
        if (over) {
          events.add(NoteOff(note));
        }
        return over;
      });

  // Which notes the song plays itself: all of them while listening, the
  // other hand's while one hand is practised with it on; null for none.
  bool Function(PlayAlongNoteEntity note)? _heard(
    PlayAlongStoreReadyState state,
  ) {
    if (state.listening) {
      return (_) => true;
    }
    if (!viewStore.state.otherHand) {
      return null;
    }
    return switch (viewStore.state.hands) {
      PlayAlongHands.right => (n) => n.left && !n.right,
      PlayAlongHands.left => (n) => n.right && !n.left,
      PlayAlongHands.both || PlayAlongHands.either => null,
    };
  }

  // The caller lets go of whatever listening left sounding (see
  // stopListening).
  void close() {
    stop();
    store.state = PlayAlongStoreState.initial();
  }

  // The list only helps to open a song again: when it can't be read, the
  // failure is raised without taking the song's place.
  Future<void> _showRecent() async {
    final result = await songRepository.recent();
    if (result.isFailure) {
      result.failure.throwError();
    }
    recentStore.songs = result.success;
  }

  void stop() {
    playAlongRepository.stop();
    cursor.heard.clear();
    cursor.update(playing: false);
  }

  List<MidiEvent> _releaseHeard() {
    final released = [for (final note in cursor.heard.keys) NoteOff(note)];
    cursor.heard.clear();
    return released;
  }

  // Where playing from `quarters` stops (and goes back to the loop's start,
  // when there is one): the loop's end, or the song's from past it.
  static double _stop(PlayAlongStoreReadyState state, double quarters) =>
      state.loopEnd != null && quarters < state.until ? state.until : state.end;

  // When the note at the cursor starts: the step waiting, or the last note
  // the cursor has reached.
  double _noteAt(PlayAlongStoreReadyState state) {
    if (state.step case final step? when !state.listening) {
      return step.quarters;
    }
    var at = 0.0;
    for (final n in state.notes) {
      if (n.start > cursor.quarters + 1e-6) {
        break;
      }
      at = n.start;
    }
    return at;
  }

  void _updateView(
    PlayAlongViewStoreState Function(PlayAlongViewStoreState state) change,
  ) {
    viewStore.state = change(viewStore.state);
    final state = store.state;
    scoreView.setOptions(
      _scoreOptions(
        viewStore.state,
        state is PlayAlongStoreReadyState ? state.song.score : null,
      ),
    );
  }

  static ScoreViewOptionsEntity _scoreOptions(
    PlayAlongViewStoreState view,
    ScoreEntity? score,
  ) => ScoreViewOptionsEntity(
    noteNames: view.shownNoteNames,
    fingering: view.fingering,
    staffSpace: view.staffSpace,
    horizontal: view.horizontal,
    hiddenStaves: score == null ? const {} : _staves(score, view.hiddenHands),
  );

  // The staves of those hands, as the steps tell them apart: on a part of
  // two or more staves the top one is the right hand's and the others the
  // left's; a part of one staff is either hand's, so it stays.
  static Set<int> _staves(ScoreEntity score, Set<PlayAlongHands> hands) {
    if (hands.isEmpty) {
      return const {};
    }
    final count = <String, int>{};
    for (final staff in score.staves) {
      count[staff.part] = (count[staff.part] ?? 0) + 1;
    }
    final seen = <String>{};
    return {
      for (final (i, staff) in score.staves.indexed)
        if (count[staff.part]! > 1 &&
            hands.contains(
              seen.add(staff.part) ? PlayAlongHands.right : PlayAlongHands.left,
            ))
          i,
    };
  }

  // The piano parts, or the first one with pitches when there is none.
  static Set<String> _yours(SongEntity song) {
    final pitched = song.parts.where(song.isPitched);
    final pianos = pitched
        .where(
          (part) =>
              part.toLowerCase().contains('piano') ||
              song.partName(part).toLowerCase().contains('piano'),
        )
        .toSet();
    return pianos.isNotEmpty ? pianos : pitched.take(1).toSet();
  }

  void _reach(PlayAlongStepEntity? step) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    // Played before the cursor got there: it jumps to what was played, so
    // it never waits on notes already done.
    final played = state.step;
    final quarters = played != null && cursor.quarters < played.quarters
        ? played.quarters
        : cursor.quarters;
    cursor.update(
      quarters: quarters,
      until: step?.quarters ?? _stop(state, quarters),
    );
    store.state = state.copyWith(
      step: step,
      justPlayed: played?.notes ?? const {},
    );
  }
}
