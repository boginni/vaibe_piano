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
import '../../../domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';
import 'records/note_span_record.dart';
import 'records/part_note_record.dart';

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

  /// How hard the app strikes what it plays, from 0 to 1.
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

    final lastSong = recentStore.songs.firstOrNull;

    if (lastSong == null || store.state is! PlayAlongStoreInitialState) {
      return;
    }

    final wasOpenResult = await songRepository.wasOpen();

    if (wasOpenResult.isFailure) {
      wasOpenResult.failure.throwError();
    }

    if (wasOpenResult.success) {
      await load(lastSong.path);
    }
  }

  void setNoteNames(bool on) => _updateView((s) => s.copyWith(noteNames: on));

  void setFingering(bool on) => _updateView((s) => s.copyWith(fingering: on));

  void showHands(Set<PlayAlongHandsEnum> shownHands) {
    if (shownHands.isEmpty) {
      return;
    }

    _updateView(
      (s) => s.copyWith(
        hiddenHands: {PlayAlongHandsEnum.right, PlayAlongHandsEnum.left}
            .difference(
              shownHands,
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

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is PlayAlongStoreSuccessState) {
      store.state = state.copyWith(live: state.live.at(speed));
    }
  }

  int? get bpm => switch (store.state) {
    PlayAlongStoreSuccessState(:final song) => song.timing.bpmAt(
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
    final pickResult = await songRepository.pick(label: label);

    if (pickResult.isFailure) {
      store.state = PlayAlongStoreState.failure(pickResult.failure);

      pickResult.failure.throwError();
    }

    final path = pickResult.success;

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
      _openSong(path, () => songRepository.load(path));

  /// A level is played live, both hands at its own speed, from the start.
  Future<void> openLevel(LevelEntity level) => _openSong(
    level.path,
    () => songRepository.loadLevel(level),
    level: level,
  );

  Future<void> _openSong(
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

    final fingeringResult = await fingeringRepository.apply(
      path,
      result.success,
    );
    final song = fingeringResult.isFailure
        ? result.success
        : fingeringResult.success;
    final placeResult = level == null
        ? await songPlaceRepository.read(path)
        : const Result<SongPlaceEntity?>.success(null);
    final place = placeResult.isFailure ? null : placeResult.success;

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

    final keptParts = {...?place?.parts}
      ..retainAll(song.parts.where(song.isPitched));
    final parts = keptParts.isEmpty ? _yourParts(song) : keptParts;

    session
      ..clear()
      ..paused = false;

    final ready = PlayAlongStoreState.success(
      path: path,
      song: song,
      parts: parts,
      notes: playAlongRepository.notesOf(
        song,
        parts: {for (final i in song.instruments) i.part},
      ),
      level: level,
    ) as PlayAlongStoreSuccessState;

    store.state = place == null
        ? ready
        : ready.copyWith(
            loopStart: place.loopStart,
            loopEnd: place.loopEnd,
            savedPlace: place,
          );

    final savedQuarters = place?.quarters ?? 0;

    startFrom(savedQuarters < ready.end ? savedQuarters : 0);

    if (fingeringResult.isFailure) {
      fingeringResult.failure.throwError();
    }

    if (placeResult.isFailure) {
      placeResult.failure.throwError();
    }
  }

  Future<void> keepPlace() async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState || state.level != null) {
      return;
    }

    final place = _currentPlace(state);

    store.state = state.copyWith(savedPlace: place);

    final result = await songPlaceRepository.save(state.path, place);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  SongPlaceEntity _currentPlace(PlayAlongStoreSuccessState state) =>
      SongPlaceEntity(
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

  void _keepWhenMoved(PlayAlongStoreSuccessState state) {
    if (state.level != null) {
      return;
    }

    final savedPlace = state.savedPlace;

    final place = _currentPlace(state);
    final beats = state.song.score.beatsPerBar;

    int bar(double quarters) => (quarters / beats + 1e-6).floor();

    if (savedPlace != null &&
        savedPlace.loopStart == place.loopStart &&
        savedPlace.loopEnd == place.loopEnd &&
        savedPlace.parts.length == place.parts.length &&
        savedPlace.parts.containsAll(place.parts) &&
        savedPlace.hands == place.hands &&
        savedPlace.speed == place.speed &&
        savedPlace.noteNames == place.noteNames &&
        savedPlace.zoom == place.zoom &&
        savedPlace.horizontal == place.horizontal &&
        savedPlace.follow == place.follow &&
        savedPlace.trace == place.trace &&
        savedPlace.rightHandHidden == place.rightHandHidden &&
        savedPlace.leftHandHidden == place.leftHandHidden &&
        bar(savedPlace.quarters) == bar(place.quarters)) {
      return;
    }

    unawaited(keepPlace());
  }

  Future<FingeringPasteEntity?> pasteFingering() async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    _clearTraces();

    if (state.listening) {
      cursor.update(
        quarters: quarters,
        until: _stopQuarters(state, quarters),
        playing: true,
      );

      return;
    }

    if (_live) {
      final firstStep = playAlongRepository.startLive(
        state.song,
        parts: state.parts,
        hands: viewStore.state.hands,
        from: quarters,
        until: _stopQuarters(state, quarters),
      );
      final startQuarters = firstStep?.quarters ?? quarters;

      store.state = state.copyWith(
        step: firstStep,
        wrongNotes: const {},
        live: LiveScoreEntity(
          from: startQuarters,
          whole: state.loopEnd == null && _startsSong(state, startQuarters),
          speed: viewStore.state.speed,
        ),
        result: null,
      );

      cursor.update(
        timing: state.song.timing,
        quarters: startQuarters,
        until: startQuarters,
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
      until: _stopQuarters(state, quarters),
      onStep: _reachStep,
    );
  }

  void startOver() {
    final state = store.state;

    if (state is PlayAlongStoreSuccessState) {
      startFrom(state.from);
    }
  }

  /// To a bar's start: back to this one's, or the one's before when there.
  void moveByBar({required bool forward}) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final beats = state.song.score.beatsPerBar;

    final quarters = state.listening
        ? cursor.quarters
        : state.step?.quarters ?? cursor.quarters;

    final bar = forward
        ? ((quarters + 1e-6) / beats).floor() + 1
        : ((quarters - 1e-6) / beats).ceil() - 1;
    final barStart = math.max(0, bar) * beats.toDouble();

    if (barStart < state.end) {
      startFrom(barStart);
    }
  }

  void setLoopStart() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    store.state = state.copyWith(loopStart: null, loopEnd: null);
    startFrom(state.step?.quarters ?? cursor.quarters);
  }

  void setAccompaniment(bool on) =>
      _updateView((s) => s.copyWith(accompaniment: on));

  void seek(Duration time) {
    final timing = cursor.timing;

    if (timing != null) {
      startFrom(math.max(0, timing.quartersAt(time.inMicroseconds / 1e6)));
    }
  }

  void togglePart(String part) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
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

    if (state is PlayAlongStoreSuccessState && !state.listening) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  void notePlayed(int note) {
    if (session.paused) {
      return;
    }

    final state = store.state;

    if (state is PlayAlongStoreSuccessState && !state.listening) {
      session
        ..struck[note] = cursor.quarters
        ..started = true;
    }

    if (_live && state is PlayAlongStoreSuccessState && !state.listening) {
      return _strikeNote(state, note);
    }

    if (viewStore.state.restartOnMistakes &&
        state is PlayAlongStoreSuccessState &&
        !state.listening &&
        state.step != null &&
        !state.step!.notes.contains(note) &&
        !state.justPlayed.contains(note)) {
      store.state = state.copyWith(wrongNotes: {...state.wrongNotes, note});
      return;
    }

    playAlongRepository.notePlayed(note);
  }

  void pedal({required bool pressed}) => _scoreUnheld(
    playAlongRepository.pedal(
      pressed: pressed,
      quarters: _releasedAt,
      window: _toleranceQuarters(),
    ),
  );

  /// Letting go while paused is no fault.
  double get _releasedAt => session.paused ? double.infinity : cursor.quarters;

  void _scoreUnheld(List<double> unheld) {
    final state = store.state;

    if (unheld.isEmpty ||
        state is! PlayAlongStoreSuccessState ||
        state.result != null) {
      return;
    }

    store.state = state.copyWith(
      live: unheld.fold(
        state.live,
        (live, missingShare) => live!.letGo(missingShare),
      ),
    );
  }

  /// Whether the song went back, for a mistake, to be tried again.
  bool noteReleased(int note) {
    if (session.struck.remove(note) case final start?) {
      // BUG: a loop that comes round while the note is held leaves its end
      // before its start in the export.
      session.played.add(
        PlayedNoteEntity(note: note, start: start, end: cursor.quarters),
      );
    }

    if (_live) {
      _scoreUnheld(
        playAlongRepository.release(
          note,
          quarters: _releasedAt,
          window: _toleranceQuarters(),
        ),
      );
    }

    final state = store.state;

    if (state is! PlayAlongStoreSuccessState ||
        !state.wrongNotes.contains(note)) {
      return false;
    }

    final wrongNotes = {...state.wrongNotes}..remove(note);

    store.state = state.copyWith(wrongNotes: wrongNotes);

    if (wrongNotes.isNotEmpty || _live) {
      return false;
    }

    _restartAtMistake();

    return true;
  }

  /// The one of the pitches heard together that is being played: the
  /// nearest to the note the sheet expects or to the median of the latest.
  HeardPitchEntity primary(List<HeardPitchEntity> pitches) {
    if (pitches.length < 2) {
      return pitches.single;
    }

    final state = store.state;

    final recentPitches = [...traces.recent]..sort();
    final index = playAlongRepository.primaryPitch(
      [for (final pitch in pitches) pitch.exactNote],
      expectedNotes: state is PlayAlongStoreSuccessState && !state.listening
          ? state.step?.notes ?? const {}
          : const {},
      recentPitch: recentPitches.isEmpty
          ? null
          : recentPitches[recentPitches.length ~/ 2],
    );

    return pitches[index];
  }

  void heard(List<HeardPitchEntity> pitches) {
    if (pitches.isEmpty || session.paused) {
      return;
    }

    if (store.state case PlayAlongStoreSuccessState(listening: false)) {
      session
        ..heard.add(
          HeardPitchesRecord(quarters: cursor.quarters, pitches: pitches),
        )
        ..started = true;
    }

    traces.recent.add(primary(pitches).exactNote);

    if (traces.recent.length > recentPitchesKept) {
      traces.recent.removeAt(0);
    }

    sounding(pitches);
  }

  void sounding(List<HeardPitchEntity> pitches) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState ||
        !_isTracing(state) ||
        session.paused) {
      return;
    }

    final quarters = cursor.quarters;

    if (traces.last case final lastQuarters? when quarters < lastQuarters) {
      traces.done.addAll(_dotsOf(state));

      traces.dots.clear();
    }

    traces.last = quarters;

    for (final pitch in pitches) {
      traces.dots
          .putIfAbsent(pitch.note, () => [])
          .add(
            ScoreTracePointRecord(quarters: quarters, cents: pitch.cents),
          );
    }

    traces.sheet.traces = [...traces.done, ..._dotsOf(state)];
  }

  bool _isTracing(PlayAlongStoreSuccessState state) =>
      viewStore.state.trace && !state.listening;

  /// A trace per note, so each goes on the staff that note is written on.
  List<ScoreTraceEntity> _dotsOf(PlayAlongStoreSuccessState state) => [
    for (final MapEntry(:key, :value) in traces.dots.entries)
      ScoreTraceEntity(
        note: key,
        part: state.parts.firstOrNull,
        points: value,
        placement: ScoreTracePlacementEnum.pitch,
        dots: true,
      ),
  ];

  /// What was played since the song opened, with the song's notes of the
  /// player's parts over that time.
  Future<void> exportSession() async {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final times = [
      for (final note in session.played) ...[note.start, note.end],
      for (final reading in session.heard) reading.quarters,
    ];
    final firstQuarters = times.isEmpty ? 0.0 : times.reduce(math.min);

    final lastQuarters = times.isEmpty ? 0.0 : times.reduce(math.max);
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
          for (final note in state.notes)
            if (state.parts.contains(note.part) &&
                note.end > firstQuarters &&
                note.start <= lastQuarters)
              PlayedNoteEntity(
                note: note.note,
                start: note.start,
                end: note.end,
              ),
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

    if (state is PlayAlongStoreSuccessState && !state.listening) {
      startFrom(state.step?.quarters ?? cursor.quarters);
    }
  }

  bool get _live =>
      viewStore.state.mode == PracticeModeEnum.live || _level != null;

  LevelEntity? get _level => switch (store.state) {
    PlayAlongStoreSuccessState(:final level) => level,
    _ => null,
  };

  PrecisionEntity get _precision => switch (_level) {
    final level? => PrecisionEntity(toleranceSeconds: level.toleranceSeconds),
    null => const PrecisionEntity(),
  };

  /// Quarter notes a second, as fast as the cursor runs.
  double get _pace => (cursor.timing?.bpm ?? 0) / 60 * cursor.speed;

  double _toleranceQuarters() => _precision.toleranceSeconds * _pace;

  bool _startsSong(PlayAlongStoreSuccessState state, double quarters) {
    final hands = viewStore.state.hands;

    return !state.notes.any(
      (n) =>
          n.start < quarters - 1e-6 &&
          state.parts.contains(n.part) &&
          (hands != PlayAlongHandsEnum.right || n.right) &&
          (hands != PlayAlongHandsEnum.left || n.left),
    );
  }

  /// The run is over: what was left unplayed is missed, and it is scored.
  ScoreAttemptEntity? _finishRun() {
    _judgePassed(double.infinity);

    final state = store.state;

    if (state is! PlayAlongStoreSuccessState || state.live.judged == 0) {
      return null;
    }

    final live = state.live;

    final beats = state.song.score.beatsPerBar;

    return ScoreAttemptEntity(
      playedAt: DateTime.now(),
      score: live.score,
      playedNotes: live.playedNotes,
      missed: live.missed.length,
      wrong: live.wrong,
      speed: live.speed,
      letGoEarly: live.letGoEarly,
      hands: viewStore.state.hands,
      firstBar: (live.from / beats + 1e-6).floor() + 1,
      lastBar: math.max(
        1,
        (_stopQuarters(state, live.from) / beats - 1e-6).ceil(),
      ),
      whole: live.whole,
    );
  }

  void dismissResult() {
    final state = store.state;

    if (state is PlayAlongStoreSuccessState) {
      store.state = state.copyWith(result: null);
    }
  }

  /// Before the first note nothing counts, right or wrong.
  void _strikeNote(PlayAlongStoreSuccessState state, int note) {
    final off = playAlongRepository.strike(
      note,
      quarters: cursor.quarters,
      window: _toleranceQuarters(),
    );

    final played = off != null;

    final running = cursor.moving;

    if (played && !running) {
      cursor.update(until: _stopQuarters(state, cursor.quarters));
    }

    final pace = _pace;

    store.state = state.copyWith(
      live: played
          ? state.live.hit(_precision.credit(pace == 0 ? 0 : off / pace))
          : running
          ? state.live.mistake()
          : null,
      result: played ? null : state.result,
      wrongNotes: played || !running ? null : {...state.wrongNotes, note},
      step: playAlongRepository.upcoming(),
    );
  }

  void _judgePassed(double quarters) {
    final missed = playAlongRepository.pass(
      quarters,
      window: _toleranceQuarters(),
    );

    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final nextStep = playAlongRepository.upcoming();

    if (missed.isEmpty && identical(nextStep, state.step)) {
      return;
    }

    store.state = state.copyWith(
      live: state.live.miss(missed),
      step: nextStep,
    );
  }

  void setRestartOnMistakes(bool on) {
    _updateView((s) => s.copyWith(restartOnMistakes: on));
    final state = store.state;

    if (!on && state is PlayAlongStoreSuccessState) {
      store.state = state.copyWith(wrongNotes: const {});
    }
  }

  void _restartAtMistake() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    if (state.loopStart != null || state.loopEnd != null) {
      startFrom(state.from);

      return;
    }

    final beats = state.song.score.beatsPerBar;
    final quarters = state.step?.quarters ?? cursor.quarters;

    startFrom(((quarters + 1e-6) / beats).floor() * beats.toDouble());
  }

  void listen() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState || state.listening) {
      return;
    }

    playAlongRepository.stop();

    store.state = state.copyWith(listening: true, step: null);
    cursor.update(until: _stopQuarters(state, cursor.quarters), playing: true);
  }

  List<SongEventEntity> stopListening() {
    final releaseEvents = _releaseHeard();

    final state = store.state;

    if (state is PlayAlongStoreSuccessState && state.listening) {
      store.state = state.copyWith(listening: false);
      startFrom(cursor.quarters);
    }

    return releaseEvents;
  }

  /// Pausing stops playback and holds the cursor; nothing played reaches the
  /// song until it goes on. What sounds is let go.
  List<SongEventEntity> togglePause() {
    if (session.paused) {
      session.paused = false;

      return const [];
    }

    final events = stopListening();

    session.paused = true;

    return events;
  }

  void clearPlayed() {
    _clearTraces();
    session.clear();
  }

  List<SongEventEntity> toggleListening() {
    session.paused = false;
    final state = store.state;

    if (state is PlayAlongStoreSuccessState && state.listening) {
      return stopListening();
    }

    listen();

    return const [];
  }

  List<SongEventEntity> advance(Duration elapsed) {
    final timing = cursor.timing;
    final state = store.state;

    if (timing == null || state is! PlayAlongStoreSuccessState) {
      return const [];
    }

    _keepWhenMoved(state);

    if (session.paused) {
      final events = <SongEventEntity>[];

      _letGo(events, cursor.quarters, all: true);

      return events;
    }

    final isHeard = _playedByApp(state);
    final events = <SongEventEntity>[];

    _letGo(events, cursor.quarters, all: isHeard == null);

    if (!cursor.moving) {
      return events;
    }

    final startQuarters = cursor.quarters;
    final endQuarters = math.min(
      cursor.until,
      startQuarters +
          elapsed.inMicroseconds / 1e6 * timing.bpm / 60 * cursor.speed,
    );

    _letGo(events, endQuarters);

    if (isHeard != null) {
      for (final note in state.notes) {
        if (note.start >= endQuarters) {
          break;
        }

        if (note.start < startQuarters || !isHeard(note)) {
          continue;
        }

        final key = PartNoteRecord(part: note.part, note: note.note);

        if (cursor.heard.containsKey(key)) {
          events.add(SongEventEntity(note.part, NoteOffEvent(note.note)));
        }

        events.add(
          SongEventEntity(note.part, NoteOnEvent(note.note, playbackVelocity)),
        );

        cursor.heard[key] = NoteSpanRecord(start: note.start, end: note.end);
      }
    }

    cursor.update(quarters: endQuarters);

    if (_live && !state.listening) {
      _judgePassed(endQuarters);
    }

    if (endQuarters < _stopQuarters(state, startQuarters)) {
      return events;
    }

    final result = _live && !state.listening ? _finishRun() : null;

    if (state.listening) {
      events.addAll(_releaseHeard());

      if (state.loopEnd == null) {
        store.state = state.copyWith(listening: false);
      }

      startFrom(state.from);
    } else if (state.loopEnd != null && (_live || state.step == null)) {
      startFrom(state.from);
    }

    if (store.state case final PlayAlongStoreSuccessState ready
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
    final over = all || quarters >= span.end || quarters < span.start;

    if (over) {
      events.add(SongEventEntity(key.part, NoteOffEvent(key.note)));
    }

    return over;
  });

  bool Function(PlayAlongNoteEntity note)? _playedByApp(
    PlayAlongStoreSuccessState state,
  ) {
    if (state.listening) {
      return (_) => true;
    }

    if (!viewStore.state.accompaniment) {
      return null;
    }

    final yours = state.parts;
    final Set<String> otherParts = {
      for (final instrument in state.song.instruments)
        if (!yours.contains(instrument.part)) instrument.part,
    };

    bool otherHand(PlayAlongNoteEntity note) => switch (viewStore.state.hands) {
      PlayAlongHandsEnum.right => note.left && !note.right,
      PlayAlongHandsEnum.left => note.right && !note.left,
      PlayAlongHandsEnum.both || PlayAlongHandsEnum.either => false,
    };

    return (n) =>
        otherParts.contains(n.part) || (yours.contains(n.part) && otherHand(n));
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
    final releaseEvents = [
      for (final heardNote in cursor.heard.keys)
        SongEventEntity(heardNote.part, NoteOffEvent(heardNote.note)),
    ];

    cursor.heard.clear();

    return releaseEvents;
  }

  static double _stopQuarters(
    PlayAlongStoreSuccessState state,
    double quarters,
  ) =>
      state.loopEnd != null && quarters < state.until ? state.until : state.end;

  double _noteAt(PlayAlongStoreSuccessState state) {
    if (state.step case final step? when !state.listening) {
      return step.quarters;
    }

    var noteStart = 0.0;

    for (final note in state.notes) {
      if (note.start > cursor.quarters + 1e-6) {
        break;
      }

      noteStart = note.start;
    }

    return noteStart;
  }

  void _updateView(
    PlayAlongViewStoreState Function(PlayAlongViewStoreState state) change,
  ) {
    viewStore.state = change(viewStore.state);
    final state = store.state;

    scoreView.setOptions(
      _scoreOptions(
        viewStore.state,
        state is PlayAlongStoreSuccessState ? state.song.score : null,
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
    hiddenStaves: score == null
        ? const {}
        : _hiddenStaves(score, view.hiddenHands),
  );

  static Set<int> _hiddenStaves(
    ScoreEntity score,
    Set<PlayAlongHandsEnum> hands,
  ) {
    if (hands.isEmpty) {
      return const {};
    }

    final count = <String, int>{};

    for (final staff in score.staves) {
      count[staff.part] = (count[staff.part] ?? 0) + 1;
    }

    final seen = <String>{};

    return {
      for (var i = 0; i < score.staves.length; i++)
        if (count[score.staves[i].part]! > 1 &&
            hands.contains(
              seen.add(score.staves[i].part)
                  ? PlayAlongHandsEnum.right
                  : PlayAlongHandsEnum.left,
            ))
          i,
    };
  }

  static Set<String> _yourParts(SongEntity song) {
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

  void _reachStep(PlayAlongStepEntity? step) {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final playedStep = state.step;
    final quarters = playedStep != null && cursor.quarters < playedStep.quarters
        ? playedStep.quarters
        : cursor.quarters;

    cursor.update(
      quarters: quarters,
      until: step?.quarters ?? _stopQuarters(state, quarters),
    );

    store.state = state.copyWith(
      step: step,
      justPlayed: playedStep?.notes ?? const {},
    );
  }
}
