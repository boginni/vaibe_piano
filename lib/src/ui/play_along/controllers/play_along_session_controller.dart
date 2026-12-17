import 'dart:async';
import 'dart:math' as math;

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../../domain/repositories/session_export_repository.dart';
import 'play_along_store.dart';
import 'play_along_session_store.dart';
import 'play_along_view_store.dart';
import 'play_along_trace_controller.dart';

class PlayAlongSessionController {
  const PlayAlongSessionController(
    this.sessionExportRepository, {
    required this.store,
    required this.viewStore,
    required this.session,
    required this.traceController,
  });

  final SessionExportRepository sessionExportRepository;
  final PlayAlongStore store;
  final PlayAlongViewStore viewStore;
  final PlayAlongSessionStore session;
  final PlayAlongTraceController traceController;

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
    final expectedNotes = state.notes.where(
      (note) =>
          state.parts.contains(note.part) &&
          note.end > firstQuarters &&
          note.start <= lastQuarters,
    );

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
          for (final note in expectedNotes)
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

  bool get canOpenExports => sessionExportRepository.canOpenFolder;

  Future<void> openExports() async {
    session.failure = null;
    final result = await sessionExportRepository.openFolder();

    if (result.isFailure) {
      session.failure = result.failure;
      result.failure.throwError();
    }
  }

  void clear() {
    traceController.clear();
    session.clear();
  }
}
