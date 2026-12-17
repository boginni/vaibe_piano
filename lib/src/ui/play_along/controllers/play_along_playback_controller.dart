import 'dart:math' as math;

import '../../../domain/dto/entities/midi_event.dart';
import '../../../domain/dto/entities/play_along/play_along_hands_enum.dart';
import '../../../domain/dto/entities/play_along/play_along_note_entity.dart';
import '../../../domain/dto/entities/play_along/song_event_entity.dart';
import '../../../domain/repositories/play_along_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';
import 'play_along_session_store.dart';
import 'play_along_view_store.dart';
import 'play_along_run_controller.dart';
import 'play_along_scoring_controller.dart';
import 'records/note_span_record.dart';
import 'records/part_note_record.dart';

class PlayAlongPlaybackController {
  const PlayAlongPlaybackController(
    this.playAlongRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.session,
    required this.scoringController,
    required this.runController,
    this.playbackVelocity = 0.7,
  });

  final PlayAlongRepository playAlongRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongSessionStore session;
  final PlayAlongScoringController scoringController;
  final PlayAlongRunController runController;

  /// How hard the app strikes what it plays, from 0 to 1.
  final double playbackVelocity;

  void listen() {
    final state = store.state;

    if (state is! PlayAlongStoreSuccessState || state.listening) {
      return;
    }

    playAlongRepository.stop();

    store.state = state.copyWith(listening: true, step: null);
    cursor.update(until: state.stopAfter(cursor.quarters), playing: true);
  }

  List<SongEventEntity> stopListening() {
    final releaseEvents = _releaseHeard();

    final state = store.state;

    if (state is PlayAlongStoreSuccessState && state.listening) {
      store.state = state.copyWith(listening: false);
      runController.startFrom(cursor.quarters);
    }

    return releaseEvents;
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

  List<SongEventEntity> advance(Duration elapsed) {
    final timing = cursor.timing;
    final state = store.state;

    if (timing == null || state is! PlayAlongStoreSuccessState) {
      return const [];
    }

    if (session.paused) {
      final events = <SongEventEntity>[];

      _letGo(events, cursor.quarters, all: true);

      return events;
    }

    final isHeard = _playedByApp(state);
    final events = <SongEventEntity>[];

    _letGo(events, cursor.quarters, all: isHeard == null);

    if (cursor.moving == false) {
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

        if (note.start < startQuarters) {
          continue;
        }

        if (isHeard(note) == false) {
          continue;
        }

        final partNote = PartNoteRecord(part: note.part, note: note.note);

        if (cursor.heard.containsKey(partNote)) {
          events.add(SongEventEntity(note.part, NoteOffEvent(note.note)));
        }

        events.add(
          SongEventEntity(
            note.part,
            NoteOnEvent(note.note, playbackVelocity),
            hand: note.hand,
          ),
        );

        cursor.heard[partNote] = NoteSpanRecord(
          start: note.start,
          end: note.end,
        );
      }
    }

    cursor.update(quarters: endQuarters);

    final isLivePractice = scoringController.isLive && state.listening == false;

    if (isLivePractice) {
      scoringController.judgePassed(endQuarters);
    }

    if (endQuarters < state.stopAfter(startQuarters)) {
      return events;
    }

    final result = isLivePractice ? scoringController.finishRun() : null;
    final hasLoopToComeRound =
        state.loopEnd != null &&
        (scoringController.isLive || state.step == null);

    if (state.listening) {
      events.addAll(_releaseHeard());

      if (state.loopEnd == null) {
        store.state = state.copyWith(listening: false);
      }

      runController.startFrom(state.from);
    } else if (hasLoopToComeRound) {
      runController.startFrom(state.from);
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
  }) => cursor.heard.removeWhere((partNote, span) {
    final over = all || quarters >= span.end || quarters < span.start;

    if (over) {
      events.add(SongEventEntity(partNote.part, NoteOffEvent(partNote.note)));
    }

    return over;
  });

  bool Function(PlayAlongNoteEntity note)? _playedByApp(
    PlayAlongStoreSuccessState state,
  ) {
    if (state.listening) {
      return (_) => true;
    }

    if (viewStore.state.accompaniment == false) {
      return null;
    }

    final yours = state.parts;
    final otherParts = state.song.instruments
        .map((instrument) => instrument.part)
        .where((part) => yours.contains(part) == false)
        .toSet();

    bool otherHand(PlayAlongNoteEntity note) => switch (viewStore.state.hands) {
      PlayAlongHandsEnum.right => note.left && !note.right,
      PlayAlongHandsEnum.left => note.right && !note.left,
      PlayAlongHandsEnum.both || PlayAlongHandsEnum.either => false,
    };

    return (n) =>
        otherParts.contains(n.part) || (yours.contains(n.part) && otherHand(n));
  }

  List<SongEventEntity> _releaseHeard() {
    final releaseEvents = [
      for (final heardNote in cursor.heard.keys)
        SongEventEntity(heardNote.part, NoteOffEvent(heardNote.note)),
    ];

    cursor.heard.clear();

    return releaseEvents;
  }
}
