import 'dart:async';
import 'dart:math' as math;

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../../domain/repositories/session_export_repository.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/play_along/live_score_entity.dart';
import '../../../domain/dto/entities/play_along/practice_mode_enum.dart';
import '../../../domain/dto/entities/play_along/precision_entity.dart';
import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../../domain/dto/entities/settings/note_naming_enum.dart';
import '../../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import '../../../domain/dto/entities/play_along/fingering_paste_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_step_entity.dart';
import '../../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../../domain/dto/entities/play_along/song_entity.dart';
import '../../../domain/dto/entities/play_along/song_event_entity.dart';
import '../../../domain/dto/entities/play_along/song_place_entity.dart';
import '../../../domain/repositories/fingering_repository.dart';
import '../../../domain/repositories/play_along_repository.dart';
import '../../../domain/repositories/selection_export_repository.dart';
import '../../../domain/repositories/song_place_repository.dart';
import '../../../domain/repositories/song_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_recent_store.dart';
import 'play_along_store.dart';
import 'play_along_trace_store.dart';
import 'play_along_session_store.dart';
import 'play_along_view_store.dart';

class PlayAlongController {
  const PlayAlongController(
    this.songRepository,
    this.playAlongRepository,
    this.selectionExportRepository,
    this.fingeringRepository,
    this.songPlaceRepository,
    this.sessionExportRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.recentStore,
    required this.scoreView,
    required this.traces,
    required this.session,
    this.playbackVelocity = 0.7,
    this.recentPitchesKept = 7,
  });

  final SongRepository songRepository;
  final PlayAlongRepository playAlongRepository;
  final SelectionExportRepository selectionExportRepository;
  final FingeringRepository fingeringRepository;
  final SongPlaceRepository songPlaceRepository;
  final SessionExportRepository sessionExportRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongRecentStore recentStore;
  final ScoreViewController scoreView;
  final PlayAlongTraceStore traces;
  final PlayAlongSessionStore session;

  // How hard the app strikes what it plays, from 0 to 1.
  final double playbackVelocity;
  final int recentPitchesKept;

  Future<void> init({
    List<String>? letterNames,
    List<String>? solfegeNames,
  }) async {
    _updateView(
      (s) => s.copyWith(letterNames: letterNames, solfegeNames: solfegeNames),
    );
    await _showRecent();
    final last = recentStore.songs.firstOrNull;
    if (last == null || store.state is! PlayAlongStoreInitialState) {
      return;
    }
    final open = await songRepository.wasOpen();
    if (open.isFailure) {
      open.failure.throwError();
    }
    if (open.success) {
      await load(last.path);
    }
  }

  void setNoteNames(bool on) => _updateView((s) => s.copyWith(noteNames: on));

  void setFingering(bool on) => _updateView((s) => s.copyWith(fingering: on));

  void showHands(Set<PlayAlongHandsEnum> shown) {
    if (shown.isEmpty) {
      return;
    }
    _updateView(
      (s) => s.copyWith(
        hiddenHands: {PlayAlongHandsEnum.right, PlayAlongHandsEnum.left}
            .difference(
              shown,
            ),
      ),
    );
  }

  void setHorizontal(bool on) => _updateView((s) => s.copyWith(horizontal: on));

  void setFollow(bool on) => _updateView((s) => s.copyWith(follow: on));

  void setTrace(bool on) {
    _updateView((s) => s.copyWith(trace: on));
    _clearTraces();
  }

  void setFingeringExplanation(bool on) =>
      _updateView((s) => s.copyWith(fingeringExplanation: on));

  Future<void> askFingering(FingeringRequestModeEnum mode) async {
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
      right: hands != PlayAlongHandsEnum.left,
      left: hands != PlayAlongHandsEnum.right,
      mode: mode,
      explain: viewStore.state.fingeringExplanation,
    );
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> copyFingeringRetry() async {
    final result = await fingeringRepository.retry();
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  void setNaming(NoteNamingEnum naming) =>
      _updateView((s) => s.copyWith(naming: naming));

  void setSpeed(double speed) {
    _updateView((s) => s.copyWith(speed: speed));
    cursor.update(speed: speed);
    final state = store.state;
    if (state is PlayAlongStoreReadyState) {
      store.state = state.copyWith(live: state.live.at(speed));
    }
  }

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

  Future<void> load(String path) =>
      _open(path, () => songRepository.load(path));

  // A level is played live, both hands at its own speed, from the start.
  Future<void> openLevel(LevelEntity level) =>
      _open(level.path, () => songRepository.loadLevel(level), level: level);

  Future<void> _open(
    String path,
    Future<Result<SongEntity>> Function() read, {
    LevelEntity? level,
  }) async {
    await keepPlace();
    stop();
    store.state = PlayAlongStoreState.loading();

    final result = await read();
    await _showRecent();
    if (result.isFailure) {
      store.state = PlayAlongStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final fingered = await fingeringRepository.apply(path, result.success);
    final song = fingered.isFailure ? result.success : fingered.success;
    final placed = level == null
        ? await songPlaceRepository.read(path)
        : const Result<SongPlaceEntity?>.success(null);
    final place = placed.isFailure ? null : placed.success;
    if (level != null) {
      viewStore.state = viewStore.state.copyWith(
        hands: PlayAlongHandsEnum.both,
        speed: 1,
        hiddenHands: const {},
      );
    }
    if (place != null) {
      viewStore.state = viewStore.state.copyWith(
        hands: place.hands,
        speed: place.speed,
        noteNames: place.noteNames,
        zoomIndex: PlayAlongViewStoreState.zoomIndexOf(place.zoom),
        horizontal: place.horizontal,
        follow: place.follow,
        trace: place.trace,
        hiddenHands: {
          if (place.rightHandHidden) PlayAlongHandsEnum.right,
          if (place.leftHandHidden) PlayAlongHandsEnum.left,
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
    session
      ..clear()
      ..paused = false;
    final ready = PlayAlongStoreState.ready(
      path: path,
      song: song,
      parts: parts,
      notes: playAlongRepository.notesOf(
        song,
        parts: {for (final i in song.instruments) i.part},
      ),
      level: level,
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

  Future<void> keepPlace() async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState || state.level != null) {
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
    zoom: viewStore.state.zoom,
    horizontal: viewStore.state.horizontal,
    follow: viewStore.state.follow,
    trace: viewStore.state.trace,
    rightHandHidden: viewStore.state.hiddenHands.contains(
      PlayAlongHandsEnum.right,
    ),
    leftHandHidden: viewStore.state.hiddenHands.contains(
      PlayAlongHandsEnum.left,
    ),
  );

  void _keepWhenMoved(PlayAlongStoreReadyState state) {
    if (state.level != null) {
      return;
    }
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
        saved.zoom == place.zoom &&
        saved.horizontal == place.horizontal &&
        saved.follow == place.follow &&
        saved.trace == place.trace &&
        saved.rightHandHidden == place.rightHandHidden &&
        saved.leftHandHidden == place.leftHandHidden &&
        bar(saved.quarters) == bar(place.quarters)) {
      return;
    }
    unawaited(keepPlace());
  }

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

  void startFrom(double quarters) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    _clearTraces();
    if (state.listening) {
      cursor.update(
        quarters: quarters,
        until: _stop(state, quarters),
        playing: true,
      );
      return;
    }
    if (_live) {
      final first = playAlongRepository.startLive(
        state.song,
        parts: state.parts,
        hands: viewStore.state.hands,
        from: quarters,
        until: _stop(state, quarters),
      );
      final at = first?.quarters ?? quarters;
      store.state = state.copyWith(
        step: first,
        wrongNotes: const {},
        live: LiveScoreEntity(
          from: at,
          whole: state.loopEnd == null && _startsSong(state, at),
          speed: viewStore.state.speed,
        ),
        result: null,
      );
      cursor.update(
        timing: state.song.timing,
        quarters: at,
        until: at,
        playing: true,
        speed: viewStore.state.speed,
      );
      return;
    }
    store.state = state.copyWith(step: null, result: null);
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

  // To a bar's start: back to this one's, or the one's before when there.
  void moveByBar({required bool forward}) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final beats = state.song.score.beatsPerBar;
    final at = state.listening
        ? cursor.quarters
        : state.step?.quarters ?? cursor.quarters;
    final bar = forward
        ? ((at + 1e-6) / beats).floor() + 1
        : ((at - 1e-6) / beats).ceil() - 1;
    final to = math.max(0, bar) * beats.toDouble();
    if (to < state.end) {
      startFrom(to);
    }
  }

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

  Future<void> exportLoop(SelectionExportEnum export) async {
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

  void clearLoop() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    store.state = state.copyWith(loopStart: null, loopEnd: null);
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  void setAccompaniment(bool on) =>
      _updateView((s) => s.copyWith(accompaniment: on));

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
    store.state = state.copyWith(parts: parts);
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  void setHands(PlayAlongHandsEnum hands) {
    _updateView((s) => s.copyWith(hands: hands));
    final state = store.state;
    if (state is PlayAlongStoreReadyState && !state.listening) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  void notePlayed(int note) {
    if (session.paused) {
      return;
    }
    final state = store.state;
    if (state is PlayAlongStoreReadyState && !state.listening) {
      session
        ..struck[note] = cursor.quarters
        ..started = true;
    }
    if (_live && state is PlayAlongStoreReadyState && !state.listening) {
      return _strike(state, note);
    }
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

  // The pedal holds the notes whose keys are let go.
  void pedal({required bool pressed}) => _scoreUnheld(
    playAlongRepository.pedal(
      pressed: pressed,
      at: _releasedAt,
      window: _window(),
    ),
  );

  // Letting go while paused is no fault.
  double get _releasedAt => session.paused ? double.infinity : cursor.quarters;

  void _scoreUnheld(List<double> unheld) {
    final state = store.state;
    if (unheld.isEmpty ||
        state is! PlayAlongStoreReadyState ||
        state.result != null) {
      return;
    }
    store.state = state.copyWith(
      live: unheld.fold(state.live, (live, missing) => live!.letGo(missing)),
    );
  }

  // Whether the song went back, for a mistake, to be tried again.
  bool noteReleased(int note) {
    if (session.struck.remove(note) case final start?) {
      session.played.add(
        PlayedNoteEntity(note: note, start: start, end: cursor.quarters),
      );
    }
    if (_live) {
      _scoreUnheld(
        playAlongRepository.release(note, at: _releasedAt, window: _window()),
      );
    }
    final state = store.state;
    if (state is! PlayAlongStoreReadyState ||
        !state.wrongNotes.contains(note)) {
      return false;
    }
    final wrong = {...state.wrongNotes}..remove(note);
    store.state = state.copyWith(wrongNotes: wrong);
    if (wrong.isNotEmpty || _live) {
      return false;
    }
    _restart();
    return true;
  }

  static double _midi(HeardPitchEntity pitch) =>
      69 + 12 * math.log(pitch.frequency / 440) / math.ln2;

  // The one of the pitches heard together that is being played: the
  // nearest to the note the sheet expects or to the median of the latest.
  HeardPitchEntity primary(List<HeardPitchEntity> pitches) {
    if (pitches.length < 2) {
      return pitches.single;
    }
    final state = store.state;
    final recent = [...traces.recent]..sort();
    final index = playAlongRepository.primaryPitch(
      [for (final pitch in pitches) _midi(pitch)],
      expected: state is PlayAlongStoreReadyState && !state.listening
          ? state.step?.notes ?? const {}
          : const {},
      recent: recent.isEmpty ? null : recent[recent.length ~/ 2],
    );
    return pitches[index];
  }

  // What the microphone hears: kept for the primary, and drawn.
  void heard(List<HeardPitchEntity> pitches) {
    if (pitches.isEmpty || session.paused) {
      return;
    }
    if (store.state case PlayAlongStoreReadyState(listening: false)) {
      session
        ..heard.add((cursor.quarters, pitches))
        ..started = true;
    }
    traces.recent.add(_midi(primary(pitches)));
    if (traces.recent.length > recentPitchesKept) {
      traces.recent.removeAt(0);
    }
    sounding(pitches);
  }

  // The pitches sounding now, from whatever input: each drawn as it is, a
  // dot where the cursor is, at its pitch.
  void sounding(List<HeardPitchEntity> pitches) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState ||
        !_tracing(state) ||
        session.paused) {
      return;
    }
    final at = cursor.quarters;
    if (traces.last case final last? when at < last) {
      traces.done.addAll(_dotsOf(state));
      traces.dots.clear();
    }
    traces.last = at;
    for (final pitch in pitches) {
      final midi = _midi(pitch);
      final note = midi.round();
      traces.dots.putIfAbsent(note, () => []).add((at, (midi - note) * 100));
    }
    traces.sheet.traces = [...traces.done, ..._dotsOf(state)];
  }

  bool _tracing(PlayAlongStoreReadyState state) =>
      viewStore.state.trace && !state.listening;

  // A trace per note, so each goes on the staff that note is written on.
  List<ScoreTraceEntity> _dotsOf(PlayAlongStoreReadyState state) => [
    for (final MapEntry(:key, :value) in traces.dots.entries)
      ScoreTraceEntity(
        note: key,
        part: state.parts.firstOrNull,
        points: value,
        placement: ScoreTracePlacementEnum.pitch,
        dots: true,
      ),
  ];

  // What was played since the song opened, with the song's notes of the
  // player's parts over that time.
  Future<void> exportSession() async {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final times = [
      for (final n in session.played) ...[n.start, n.end],
      for (final (at, _) in session.heard) at,
    ];
    final from = times.isEmpty ? 0.0 : times.reduce(math.min);
    final to = times.isEmpty ? 0.0 : times.reduce(math.max);
    final timing = state.song.timing;
    session.failure = null;
    final result = await sessionExportRepository.export(
      PlayedSessionEntity(
        title: state.song.title,
        description:
            'Tempo: ${timing.bpm.round()} BPM, ${timing.beatsPerBar} beats '
            'a bar, at ${(viewStore.state.speed * 100).round()}% speed.',
        notes: [...session.played],
        heard: [...session.heard],
        expected: [
          for (final n in state.notes)
            if (state.parts.contains(n.part) && n.end > from && n.start <= to)
              PlayedNoteEntity(note: n.note, start: n.start, end: n.end),
        ],
      ),
    );
    if (result.isFailure) {
      session.failure = result.failure;
      result.failure.throwError();
    }
    session.exported = result.success;
  }

  Future<void> openExports() async {
    session.failure = null;
    final result = await sessionExportRepository.openFolder();
    if (result.isFailure) {
      session.failure = result.failure;
      result.failure.throwError();
    }
  }

  void _clearTraces() {
    traces.dots.clear();
    traces.done.clear();
    traces.last = null;
    traces.recent.clear();
    if (traces.sheet.traces.isNotEmpty) {
      traces.sheet.traces = const [];
    }
  }

  void setPracticeMode(PracticeModeEnum mode) {
    if (mode == viewStore.state.mode) {
      return;
    }
    _updateView((s) => s.copyWith(mode: mode));
    final state = store.state;
    if (state is PlayAlongStoreReadyState && !state.listening) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  bool get _live =>
      viewStore.state.mode == PracticeModeEnum.live || _level != null;

  LevelEntity? get _level => switch (store.state) {
    PlayAlongStoreReadyState(:final level) => level,
    _ => null,
  };

  PrecisionEntity get _precision => switch (_level) {
    final level? => PrecisionEntity(tolerance: level.tolerance),
    null => const PrecisionEntity(),
  };

  // Quarter notes a second, as fast as the cursor runs.
  double get _pace => (cursor.timing?.bpm ?? 0) / 60 * cursor.speed;

  double _window() => _precision.tolerance * _pace;

  bool _startsSong(PlayAlongStoreReadyState state, double at) {
    final hands = viewStore.state.hands;
    return !state.notes.any(
      (n) =>
          n.start < at - 1e-6 &&
          state.parts.contains(n.part) &&
          (hands != PlayAlongHandsEnum.right || n.right) &&
          (hands != PlayAlongHandsEnum.left || n.left),
    );
  }

  // The run is over: what was left unplayed is missed, and it is scored.
  ScoreAttemptEntity? _finish() {
    _judgePassed(double.infinity);
    final state = store.state;
    if (state is! PlayAlongStoreReadyState || state.live.judged == 0) {
      return null;
    }
    final live = state.live;
    final beats = state.song.score.beatsPerBar;
    return ScoreAttemptEntity(
      playedAt: DateTime.now(),
      score: live.score,
      inTime: live.inTime,
      missed: live.missed.length,
      wrong: live.wrong,
      speed: live.speed,
      letGoEarly: live.letGoEarly,
      hands: viewStore.state.hands,
      firstBar: (live.from / beats + 1e-6).floor() + 1,
      lastBar: math.max(1, (_stop(state, live.from) / beats - 1e-6).ceil()),
      whole: live.whole,
    );
  }

  void dismissResult() {
    final state = store.state;
    if (state is PlayAlongStoreReadyState) {
      store.state = state.copyWith(result: null);
    }
  }

  void _strike(PlayAlongStoreReadyState state, int note) {
    final off = playAlongRepository.strike(
      note,
      at: cursor.quarters,
      window: _window(),
    );
    final played = off != null;
    final running = cursor.moving;
    if (played && !running) {
      cursor.update(until: _stop(state, cursor.quarters));
    }
    final pace = _pace;
    store.state = state.copyWith(
      live: played
          ? state.live.hit(_precision.credit(pace == 0 ? 0 : off / pace))
          : running
          ? state.live.mistake()
          : null,
      result: played ? null : state.result,
      // Before the first note nothing counts, right or wrong.
      wrongNotes: played || !running ? null : {...state.wrongNotes, note},
      step: playAlongRepository.upcoming(),
    );
  }

  void _judgePassed(double at) {
    final missed = playAlongRepository.pass(at, window: _window());
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    final next = playAlongRepository.upcoming();
    if (missed.isEmpty && identical(next, state.step)) {
      return;
    }
    store.state = state.copyWith(
      live: state.live.miss(missed),
      step: next,
    );
  }

  void setRestartOnMistakes(bool on) {
    _updateView((s) => s.copyWith(restartOnMistakes: on));
    final state = store.state;
    if (!on && state is PlayAlongStoreReadyState) {
      store.state = state.copyWith(wrongNotes: const {});
    }
  }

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

  void listen() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState || state.listening) {
      return;
    }
    playAlongRepository.stop();
    store.state = state.copyWith(listening: true, step: null);
    cursor.update(until: _stop(state, cursor.quarters), playing: true);
  }

  List<SongEventEntity> stopListening() {
    final released = _releaseHeard();
    final state = store.state;
    if (state is PlayAlongStoreReadyState && state.listening) {
      store.state = state.copyWith(listening: false);
      startFrom(cursor.quarters);
    }
    return released;
  }

  // Pausing stops playback and holds the cursor; nothing played reaches the
  // song until it goes on. What sounds is let go.
  List<SongEventEntity> togglePause() {
    if (session.paused) {
      session.paused = false;
      return const [];
    }
    final events = stopListening();
    session.paused = true;
    return events;
  }

  // Clears what was drawn and logged while practising.
  void clearPlayed() {
    _clearTraces();
    session.clear();
  }

  List<SongEventEntity> toggleListening() {
    session.paused = false;
    final state = store.state;
    if (state is PlayAlongStoreReadyState && state.listening) {
      return stopListening();
    }
    listen();
    return const [];
  }

  List<SongEventEntity> advance(Duration by) {
    final timing = cursor.timing;
    final state = store.state;
    if (timing == null || state is! PlayAlongStoreReadyState) {
      return const [];
    }
    _keepWhenMoved(state);
    if (session.paused) {
      final events = <SongEventEntity>[];
      _letGo(events, cursor.quarters, all: true);
      return events;
    }
    final heard = _heard(state);
    final events = <SongEventEntity>[];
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
        final key = (n.part, n.note);
        if (cursor.heard.containsKey(key)) {
          events.add(SongEventEntity(n.part, NoteOff(n.note)));
        }
        events.add(SongEventEntity(n.part, NoteOn(n.note, playbackVelocity)));
        cursor.heard[key] = (n.start, n.end);
      }
    }
    cursor.update(quarters: to);
    if (_live && !state.listening) {
      _judgePassed(to);
    }
    if (to < _stop(state, from)) {
      return events;
    }
    final result = _live && !state.listening ? _finish() : null;
    if (state.listening) {
      events.addAll(_releaseHeard());
      if (state.loopEnd == null) {
        store.state = state.copyWith(listening: false);
      }
      startFrom(state.from);
    } else if (state.loopEnd != null && (_live || state.step == null)) {
      startFrom(state.from);
    }
    if (store.state case final PlayAlongStoreReadyState ready
        when result != null) {
      store.state = ready.copyWith(result: result);
    }
    return events;
  }

  void _letGo(
    List<SongEventEntity> events,
    double quarters, {
    bool all = false,
  }) => cursor.heard.removeWhere((key, span) {
    final over = all || quarters >= span.$2 || quarters < span.$1;
    if (over) {
      events.add(SongEventEntity(key.$1, NoteOff(key.$2)));
    }
    return over;
  });

  bool Function(PlayAlongNoteEntity note)? _heard(
    PlayAlongStoreReadyState state,
  ) {
    if (state.listening) {
      return (_) => true;
    }
    if (!viewStore.state.accompaniment) {
      return null;
    }
    final yours = state.parts;
    final Set<String> others = {
      for (final instrument in state.song.instruments)
        if (!yours.contains(instrument.part)) instrument.part,
    };
    bool otherHand(PlayAlongNoteEntity n) => switch (viewStore.state.hands) {
      PlayAlongHandsEnum.right => n.left && !n.right,
      PlayAlongHandsEnum.left => n.right && !n.left,
      PlayAlongHandsEnum.both || PlayAlongHandsEnum.either => false,
    };
    return (n) =>
        others.contains(n.part) || (yours.contains(n.part) && otherHand(n));
  }

  void close() {
    stop();
    _clearTraces();
    session
      ..clear()
      ..paused = false;
    store.state = PlayAlongStoreState.initial();
    unawaited(_forgetOpen());
  }

  Future<void> _forgetOpen() async {
    final result = await songRepository.closed();
    if (result.isFailure) {
      result.failure.throwError();
    }
  }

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

  List<SongEventEntity> _releaseHeard() {
    final released = [
      for (final (part, note) in cursor.heard.keys)
        SongEventEntity(part, NoteOff(note)),
    ];
    cursor.heard.clear();
    return released;
  }

  static double _stop(PlayAlongStoreReadyState state, double quarters) =>
      state.loopEnd != null && quarters < state.until ? state.until : state.end;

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
    follow: view.follow,
    hiddenStaves: score == null ? const {} : _staves(score, view.hiddenHands),
  );

  static Set<int> _staves(ScoreEntity score, Set<PlayAlongHandsEnum> hands) {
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
              seen.add(staff.part)
                  ? PlayAlongHandsEnum.right
                  : PlayAlongHandsEnum.left,
            ))
          i,
    };
  }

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
