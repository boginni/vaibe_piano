import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/precision_entity.dart';
import 'package:vaibe_piano/src/domain/repositories/song_repository.dart';
import 'package:vaibe_piano/src/domain/factories/play_along_notes_factory.dart';
import 'package:vaibe_piano/src/external/factories/primary_pitch_factory_impl.dart';
import 'package:vaibe_piano/src/domain/repositories/play_along_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/selection_export_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/fingering_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/song_place_repository.dart';
import 'package:vaibe_piano/src/domain/repositories/session_export_repository.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_scoring_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_run_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_playback_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_session_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_fingering_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_controller.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_cursor_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_recent_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_session_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_trace_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_view_store.dart';
import 'package:vaibe_piano/src/ui/play_along/controllers/play_along_store.dart';

/// The play along's controllers, wired as in the app, on the stores and
/// repositories of a test.
PlayAlongController playAlongControllerFixture(
  SongRepository songs,
  PlayAlongRepository playAlong,
  PlayAlongNotesFactory notesFactory,
  SelectionExportRepository exports,
  FingeringRepository fingerings,
  SongPlaceRepository places,
  SessionExportRepository sessions, {
  required PlayAlongStore store,
  required PlayAlongCursorStore cursor,
  required PlayAlongViewStore viewStore,
  required PlayAlongRecentStore recentStore,
  required PlayAlongTraceStore traces,
  required PlayAlongSessionStore session,
  required ScoreViewController scoreView,
}) {
  final viewController = PlayAlongViewController(
    store: store,
    viewStore: viewStore,
    scoreView: scoreView,
  );
  final traceController = PlayAlongTraceController(
    const PrimaryPitchFactoryImpl(),
    store: store,
    cursor: cursor,
    viewStore: viewStore,
    traces: traces,
    session: session,
    viewController: viewController,
  );
  final scoringController = PlayAlongScoringController(
    playAlong,
    store: store,
    cursor: cursor,
    viewStore: viewStore,
    session: session,
    precision: const PrecisionEntity(),
  );
  final runController = PlayAlongRunController(
    playAlong,
    store: store,
    cursor: cursor,
    viewStore: viewStore,
    viewController: viewController,
    traceController: traceController,
    scoringController: scoringController,
  );

  return PlayAlongController(
    songs,
    playAlong,
    notesFactory,
    exports,
    fingerings,
    places,
    store: store,
    cursor: cursor,
    viewStore: viewStore,
    recentStore: recentStore,
    session: session,
    viewController: viewController,
    traceController: traceController,
    scoringController: scoringController,
    runController: runController,
    playbackController: PlayAlongPlaybackController(
      playAlong,
      store: store,
      cursor: cursor,
      viewStore: viewStore,
      session: session,
      scoringController: scoringController,
      runController: runController,
    ),
    sessionController: PlayAlongSessionController(
      sessions,
      store: store,
      viewStore: viewStore,
      session: session,
      traceController: traceController,
    ),
    fingeringController: PlayAlongFingeringController(
      fingerings,
      store: store,
      cursor: cursor,
      viewStore: viewStore,
      viewController: viewController,
      runController: runController,
    ),
  );
}
