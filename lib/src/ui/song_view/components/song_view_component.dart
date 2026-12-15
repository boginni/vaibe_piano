import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/piano_span_entity.dart';

import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/shell/free_play_view_enum.dart';
import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/microphone_tuner_store.dart';
import '../../play_along/components/play_along_clock_component.dart';
import '../../play_along/components/play_along_failure_component.dart';
import '../../play_along/components/play_along_sheet_component.dart';
import '../../play_along/controllers/play_along_cursor_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../shell/controllers/note_trail_store.dart';
import 'note_lanes_component.dart';
import 'song_view_success_component.dart';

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
    required this.pianoSpan,
    this.hiddenParts = const {},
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

  /// What shows the notes played without a song, when it is the blank sheet.
  final Widget blankSheet;

  final Widget songControls;
  final PianoSpanEntity Function(double width) pianoSpan;

  /// The song's instruments left off the falling notes, as off the sheet.
  final Set<String> hiddenParts;
  final double violinLanesWidth;

  @override
  Widget build(BuildContext context) {
    final violin = view.instrumentView.strings != null;

    return ValueListenableBuilder(
      valueListenable: songStore,
      builder: (context, song, child) {
        final lanes = NoteLanesComponent(
          trail: trail,
          cursor: cursor,
          microphoneStore: microphoneStore,
          tunerStore: tunerStore,
          strings: view.instrumentView.strings,
          noteNames: noteNames,
          label: view.laneLabel,
          pianoSpan: pianoSpan,
          hiddenParts: hiddenParts,
          song: song is PlayAlongStoreSuccessState ? song : null,
        );

        return switch (song) {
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
                  child: lanes,
                ),
                Expanded(child: blankSheet),
              ],
            ),
          PlayAlongStoreInitialState()
              when view.freePlayView == FreePlayViewEnum.both =>
            Column(
              children: [
                Expanded(flex: 2, child: blankSheet),
                Expanded(flex: 3, child: lanes),
              ],
            ),
          PlayAlongStoreInitialState() when violin => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: violinLanesWidth,
                child: lanes,
              ),
              Expanded(child: Center(child: status)),
            ],
          ),
          PlayAlongStoreInitialState() => Stack(
            fit: StackFit.expand,
            children: [
              lanes,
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
          PlayAlongStoreSuccessState() => PlayAlongClockComponent(
            onAdvance: onAdvance,
            child: SongViewSuccessComponent(
              songView: view.songView,
              isViolin: violin,
              violinLanesWidth: violinLanesWidth,
              lanes: lanes,
              sheet: Stack(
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
              ),
            ),
          ),
        };
      },
    );
  }
}
