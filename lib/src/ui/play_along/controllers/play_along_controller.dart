import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/levels/level_entity.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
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
import 'play_along_session_store.dart';
import 'play_along_view_store.dart';
import 'play_along_fingering_controller.dart';
import 'play_along_playback_controller.dart';
import 'play_along_run_controller.dart';
import 'play_along_scoring_controller.dart';
import 'play_along_session_controller.dart';
import 'play_along_trace_controller.dart';
import 'play_along_view_controller.dart';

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
    required this.session,
    required this.viewController,
    required this.traceController,
    required this.scoringController,
    required this.runController,
    required this.playbackController,
    required this.sessionController,
    required this.fingeringController,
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
  final PlayAlongSessionStore session;
  final PlayAlongViewController viewController;
  final PlayAlongTraceController traceController;
  final PlayAlongScoringController scoringController;
  final PlayAlongRunController runController;
  final PlayAlongPlaybackController playbackController;
  final PlayAlongSessionController sessionController;
  final PlayAlongFingeringController fingeringController;

  /// Without [reopenLast], as when the app was started to open a file, the
  /// latest song stays closed.
  Future<void> init({
    List<String>? letterNames,
    List<String>? solfegeNames,
    bool reopenLast = true,
  }) async {
    viewController.update(
      (s) => s.copyWith(letterNames: letterNames, solfegeNames: solfegeNames),
    );
    await _showRecent();

    final lastSong = recentStore.songs.firstOrNull;

    if (!reopenLast ||
        lastSong == null ||
        store.state is! PlayAlongStoreInitialState) {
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
    runController.stop();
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
      viewController.useLevel();
    }

    if (place != null) {
      viewController.usePlace(place);
    } else {
      viewController.showAllParts();
    }

    viewController.showScore(song);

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

    runController.startFrom(savedQuarters < ready.end ? savedQuarters : 0);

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
        hiddenParts: viewStore.state.hiddenParts,
        mode: viewStore.state.mode,
        accompaniment: viewStore.state.accompaniment,
        restartOnMistakes: viewStore.state.restartOnMistakes,
        mutedParts: viewStore.state.mutedParts,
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
        savedPlace.hiddenParts.length == place.hiddenParts.length &&
        savedPlace.hiddenParts.containsAll(place.hiddenParts) &&
        savedPlace.mode == place.mode &&
        savedPlace.accompaniment == place.accompaniment &&
        savedPlace.restartOnMistakes == place.restartOnMistakes &&
        savedPlace.mutedParts.length == place.mutedParts.length &&
        savedPlace.mutedParts.containsAll(place.mutedParts) &&
        bar(savedPlace.quarters) == bar(place.quarters)) {
      return;
    }

    unawaited(keepPlace());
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

    if (scoringController.isLive &&
        state is PlayAlongStoreSuccessState &&
        !state.listening) {
      return scoringController.strike(state, note);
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

  /// Whether the song went back, for a mistake, to be tried again.
  bool noteReleased(int note) {
    if (session.struck.remove(note) case final start?) {
      // BUG: a loop that comes round while the note is held leaves its end
      // before its start in the export.
      session.played.add(
        PlayedNoteEntity(note: note, start: start, end: cursor.quarters),
      );
    }

    if (scoringController.isLive) {
      scoringController.release(note);
    }

    final state = store.state;

    if (state is! PlayAlongStoreSuccessState ||
        !state.wrongNotes.contains(note)) {
      return false;
    }

    final wrongNotes = {...state.wrongNotes}..remove(note);

    store.state = state.copyWith(wrongNotes: wrongNotes);

    if (wrongNotes.isNotEmpty || scoringController.isLive) {
      return false;
    }

    runController.restartAtMistake();

    return true;
  }

  void close() {
    runController.stop();

    traceController.clear();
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

  List<SongEventEntity> advance(Duration elapsed) {
    final state = store.state;

    if (cursor.timing != null && state is PlayAlongStoreSuccessState) {
      _keepWhenMoved(state);
    }

    return playbackController.advance(elapsed);
  }
}
