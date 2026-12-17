import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/piano_span_entity.dart';

import '../../../domain/dto/entities/song_view/lane_label_enum.dart';
import '../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../../devices/components/microphone_tuner_component.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/microphone_tuner_store.dart';
import '../../play_along/controllers/play_along_cursor_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import 'falling_notes_component.dart';
import '../../shell/controllers/note_trail_store.dart';

class NoteLanesComponent extends StatelessWidget {
  const NoteLanesComponent({
    super.key,
    required this.trail,
    required this.cursor,
    required this.microphoneStore,
    required this.tunerStore,
    required this.strings,
    required this.noteNames,
    required this.label,
    required this.pianoSpan,
    this.hiddenParts = const {},
    this.song,
  });

  final NoteTrailStore trail;
  final PlayAlongCursorStore cursor;
  final MicrophoneInputStore microphoneStore;
  final MicrophoneTunerStore tunerStore;

  /// The bowed instrument whose strings are the lanes; the piano's keys when
  /// null.
  final BowedStringsEntity? strings;

  bool get violin => strings != null;
  final List<String> noteNames;
  final LaneLabelEnum label;
  final PlayAlongStoreSuccessState? song;
  final PianoSpanEntity Function(double width) pianoSpan;
  final Set<String> hiddenParts;

  @override
  Widget build(BuildContext context) {
    final lanes = FallingNotesComponent(
      trail: trail,
      cursor: cursor,
      strings: strings,
      noteNames: noteNames,
      label: label,
      pianoSpan: pianoSpan,
      hiddenParts: hiddenParts,
      song: song,
    );

    if (violin == false) {
      return lanes;
    }

    return ListenableBuilder(
      listenable: microphoneStore,
      builder: (context, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: lanes),
            if (microphoneStore.listening)
              ListenableBuilder(
                listenable: tunerStore,
                builder: (context, child) {
                  return MicrophoneTunerComponent(
                    pitches: tunerStore.pitches,
                    noteNames: noteNames,
                    compact: true,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}
