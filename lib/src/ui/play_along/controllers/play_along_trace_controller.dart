import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/repositories/play_along_repository.dart';
import 'play_along_cursor_store.dart';
import 'play_along_store.dart';
import 'play_along_trace_store.dart';
import 'play_along_session_store.dart';
import 'play_along_view_store.dart';
import '../../../domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';
import 'play_along_view_controller.dart';

class PlayAlongTraceController {
  const PlayAlongTraceController(
    this.playAlongRepository, {
    required this.store,
    required this.cursor,
    required this.viewStore,
    required this.traces,
    required this.session,
    required this.viewController,
    this.recentPitchesKept = 7,
  });

  final PlayAlongRepository playAlongRepository;
  final PlayAlongStore store;
  final PlayAlongCursorStore cursor;
  final PlayAlongViewStore viewStore;
  final PlayAlongTraceStore traces;
  final PlayAlongSessionStore session;
  final PlayAlongViewController viewController;

  final int recentPitchesKept;

  void setTrace(bool on) {
    viewController.update((s) => s.copyWith(trace: on));
    clear();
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
      expectedNotes:
          state is PlayAlongStoreSuccessState && state.listening == false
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

    if (state is! PlayAlongStoreSuccessState) {
      return;
    }

    final isTracing = _isTracing(state) && session.paused == false;

    if (isTracing == false) {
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
    for (final noteDots in traces.dots.entries)
      ScoreTraceEntity(
        note: noteDots.key,
        part: state.parts.firstOrNull,
        points: noteDots.value,
        placement: ScoreTracePlacementEnum.pitch,
        dots: true,
      ),
  ];

  void clear() {
    traces.dots.clear();

    traces.done.clear();

    traces.last = null;
    traces.recent.clear();

    if (traces.sheet.traces.isNotEmpty) {
      traces.sheet.traces = const [];
    }
  }
}
