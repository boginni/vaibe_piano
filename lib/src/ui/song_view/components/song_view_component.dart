import 'package:flutter/material.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/shell/free_play_view_enum.dart';
import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../../domain/dto/entities/song_view/song_view_enum.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/microphone_tuner_store.dart';
import '../../play_along/components/play_along_clock_component.dart';
import '../../play_along/components/play_along_failure_component.dart';
import '../../play_along/components/play_along_sheet_component.dart';
import '../../play_along/controllers/play_along_cursor_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../shell/controllers/note_trail_store.dart';
import 'note_lanes_component.dart';

class SongViewComponent extends StatelessWidget {
  const SongViewComponent({
    super.key,
    required this.songStore,
    required this.view,
    required this.status,
    required this.trail,
    required this.cursor,
    required this.microphoneStore,
    required this.tunerStore,
    required this.scoreView,
    required this.traces,
    required this.onSeek,
    required this.onAdvance,
    required this.onCloseSong,
    required this.noteNames,
    required this.blankSheet,
    required this.songControls,
    this.violinLanesWidth = 240,
  });

  final PlayAlongStore songStore;
  final ScreenViewEntity view;
  final Widget status;
  final NoteTrailStore trail;
  final PlayAlongCursorStore cursor;
  final MicrophoneInputStore microphoneStore;
  final MicrophoneTunerStore tunerStore;
  final ScoreViewController scoreView;
  final ScoreTraceStore traces;
  final ValueChanged<Duration> onSeek;
  final ValueChanged<Duration> onAdvance;
  final VoidCallback onCloseSong;
  final List<String> noteNames;

  // What shows the notes played without a song, when it is the blank sheet.
  final Widget blankSheet;

  // Over the song's sheet: pause, export, the exports' folder, clear.
  final Widget songControls;
  final double violinLanesWidth;

  NoteLanesComponent _lanes({
    required bool violin,
    PlayAlongStoreReadyState? song,
  }) => NoteLanesComponent(
    trail: trail,
    cursor: cursor,
    microphoneStore: microphoneStore,
    tunerStore: tunerStore,
    strings: violin ? view.instrumentView.strings : null,
    noteNames: noteNames,
    label: view.laneLabel,
    song: song,
  );

  @override
  Widget build(BuildContext context) {
    final violin = view.instrumentView.strings != null;
    return ValueListenableBuilder(
      valueListenable: songStore,
      builder: (context, song, child) => switch (song) {
        PlayAlongStoreInitialState()
            when view.freePlayView == FreePlayViewEnum.sheet =>
          blankSheet,
        PlayAlongStoreInitialState()
            when view.freePlayView == FreePlayViewEnum.both && violin =>
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: violinLanesWidth,
                child: _lanes(violin: true),
              ),
              Expanded(child: blankSheet),
            ],
          ),
        PlayAlongStoreInitialState()
            when view.freePlayView == FreePlayViewEnum.both =>
          Column(
            children: [
              Expanded(flex: 2, child: blankSheet),
              Expanded(flex: 3, child: _lanes(violin: false)),
            ],
          ),
        PlayAlongStoreInitialState() when violin => Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: violinLanesWidth,
              child: _lanes(violin: true),
            ),
            Expanded(child: Center(child: status)),
          ],
        ),
        PlayAlongStoreInitialState() => Stack(
          fit: StackFit.expand,
          children: [
            _lanes(violin: violin),
            Center(child: status),
          ],
        ),
        PlayAlongStoreLoadingState() => const Center(
          child: CircularProgressIndicator(),
        ),
        PlayAlongStoreFailureState(:final failure) => Center(
          child: PlayAlongFailureComponent(
            failure: failure,
            onClose: onCloseSong,
          ),
        ),
        PlayAlongStoreReadyState() => PlayAlongClockComponent(
          onAdvance: onAdvance,
          child: _readyView(song, violin: violin),
        ),
      },
    );
  }

  Widget _readyView(PlayAlongStoreReadyState song, {required bool violin}) {
    final sheet = Stack(
      fit: StackFit.expand,
      children: [
        PlayAlongSheetComponent(
          scoreView: scoreView,
          playhead: cursor,
          parts: song.song.parts,
          onSeek: onSeek,
          traces: traces,
          loopStart: song.loopStart,
          loopEnd: song.loopEnd,
          maxWidth: view.sheetWidth.maxWidth,
        ),
        Positioned(top: 8, right: 8, child: songControls),
      ],
    );
    final falling = _lanes(violin: violin, song: song);
    return switch (view.songView) {
      SongViewEnum.sheet => sheet,
      SongViewEnum.falling when violin => Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: violinLanesWidth, child: falling),
      ),
      SongViewEnum.falling => falling,
      SongViewEnum.fallingAndSheet when violin => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: violinLanesWidth, child: falling),
          Expanded(child: sheet),
        ],
      ),
      SongViewEnum.fallingAndSheet => Column(
        children: [
          Expanded(flex: 2, child: sheet),
          Expanded(flex: 3, child: falling),
        ],
      ),
    };
  }
}
