import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along_step_entity.dart';
import '../../../domain/dto/entities/song_entity.dart';
import '../../../domain/repositories/play_along_repository.dart';
import '../../../domain/repositories/song_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';
import 'play_along_view_store.dart';

class PlayAlongController {
  const PlayAlongController(
    this.songRepository,
    this.playAlongRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.scoreView,
  });

  final SongRepository songRepository;
  final PlayAlongRepository playAlongRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final ScoreViewController scoreView;

  static const listeningVelocity = 0.7;

  // The note names come in the app's language, from the page.
  void init({List<String>? letterNames, List<String>? solfegeNames}) =>
      _updateView(
        (s) => s.copyWith(letterNames: letterNames, solfegeNames: solfegeNames),
      );

  void setNoteNames(bool on) => _updateView((s) => s.copyWith(noteNames: on));

  void setNaming(NoteNaming naming) =>
      _updateView((s) => s.copyWith(naming: naming));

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

  Future<void> load(String path) async {
    stop();
    store.state = PlayAlongStoreState.loading();

    final result = await songRepository.load(path);
    if (result.isFailure) {
      store.state = PlayAlongStoreState.failure(result.failure);
      result.failure.throwError();
    }

    final song = result.success;
    scoreView.load(
      song.score,
      song.timing,
      options: _scoreOptions(viewStore.state),
    );
    final parts = _yours(song);
    store.state = PlayAlongStoreState.ready(
      song: song,
      parts: parts,
      notes: playAlongRepository.notesOf(song, parts: parts),
    );
    startFrom(0);
  }

  void startFrom(double quarters) {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState) {
      return;
    }
    if (state.listening) {
      cursor.update(quarters: quarters, until: _end(state), playing: true);
      return;
    }
    store.state = state.copyWith(step: null);
    cursor.update(
      timing: state.song.timing,
      quarters: quarters,
      until: quarters,
      playing: true,
    );
    playAlongRepository.start(
      state.song,
      parts: state.parts,
      from: quarters,
      onStep: _reach,
    );
  }

  void startOver() => startFrom(0);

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

  // On the piano's hot path.
  void notePlayed(int note) => playAlongRepository.notePlayed(note);

  // The song plays its parts from the cursor, through the piano: advance
  // returns the notes to play.
  void listen() {
    final state = store.state;
    if (state is! PlayAlongStoreReadyState || state.listening) {
      return;
    }
    playAlongRepository.stop();
    store.state = state.copyWith(listening: true, step: null);
    cursor.update(until: _end(state), playing: true);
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
  // waiting to be played. While listening it returns the notes to play and
  // let go on the way.
  List<MidiEvent> advance(Duration by) {
    final timing = cursor.timing;
    final state = store.state;
    if (timing == null || !cursor.moving) {
      return const [];
    }
    final from = cursor.quarters;
    final to = math.min(
      cursor.until,
      from + by.inMicroseconds / 1e6 * timing.bpm / 60,
    );
    if (state is! PlayAlongStoreReadyState || !state.listening) {
      cursor.update(quarters: to);
      return const [];
    }

    final events = <MidiEvent>[];
    // Ended, or left behind by a jump back.
    cursor.heard.removeWhere((note, span) {
      final over = to >= span.$2 || to < span.$1;
      if (over) {
        events.add(NoteOff(note));
      }
      return over;
    });
    for (final n in state.notes) {
      if (n.start >= to) {
        break;
      }
      if (n.start < from) {
        continue;
      }
      if (cursor.heard.containsKey(n.note)) {
        events.add(NoteOff(n.note));
      }
      events.add(NoteOn(n.note, listeningVelocity));
      cursor.heard[n.note] = (n.start, n.end);
    }
    cursor.update(quarters: to);

    if (to >= cursor.until) {
      events.addAll(_releaseHeard());
      store.state = state.copyWith(listening: false);
      startFrom(0);
    }
    return events;
  }

  // The caller lets go of whatever listening left sounding (see
  // stopListening).
  void close() {
    stop();
    store.state = PlayAlongStoreState.closed();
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

  static double _end(PlayAlongStoreReadyState state) =>
      (state.song.score.bars * state.song.score.beatsPerBar).toDouble();

  void _updateView(
    PlayAlongViewStoreState Function(PlayAlongViewStoreState state) change,
  ) {
    viewStore.state = change(viewStore.state);
    scoreView.setOptions(_scoreOptions(viewStore.state));
  }

  static ScoreViewOptionsEntity _scoreOptions(PlayAlongViewStoreState view) =>
      ScoreViewOptionsEntity(
        noteNames: view.shownNoteNames,
        staffSpace: view.staffSpace,
      );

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
    cursor.update(quarters: quarters, until: step?.quarters ?? _end(state));
    store.state = state.copyWith(step: step);
  }
}
