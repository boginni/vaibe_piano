import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../../domain/dto/entities/play_along/note_hand_enum.dart';
import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../instrument_view/components/instrument_view_component.dart';
import '../../instrument_view/piano/controllers/piano_store.dart';
import '../../instrument_view/violin/controllers/violin_store.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../controllers/held_notes_store.dart';

class ShellInstrumentViewComponent extends StatelessWidget {
  const ShellInstrumentViewComponent({
    super.key,
    required this.view,
    required this.pianoStore,
    required this.violinStore,
    required this.heldNotesStore,
    required this.songStore,
    required this.sheetStore,
    required this.onNoteDown,
    required this.onNoteUp,
    required this.noteNames,
    required this.onMoveSpan,
    required this.onShowSpanAround,
  });

  final InstrumentViewEnum view;
  final PianoStore pianoStore;
  final ViolinStore violinStore;
  final HeldNotesStore heldNotesStore;
  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final ValueChanged<int> onNoteDown;
  final ValueChanged<int> onNoteUp;
  final List<String> noteNames;
  final ValueChanged<int> onMoveSpan;
  final ValueChanged<int> onShowSpanAround;

  static Map<int, Color> _noteColors(
    BuildContext context,
    List<ScoreInstrumentEntity> instruments,
    HeldNotesStoreState held,
  ) {
    if (held.parts.isEmpty) {
      return const {};
    }

    final colors = context.instrumentColors;
    final index = {
      for (var i = 0; i < instruments.length; i++) instruments[i].part: i,
    };

    final noteColors = <int, Color>{};

    for (final heldPart in held.parts.entries) {
      final note = heldPart.key;
      final part = heldPart.value;

      final instrumentIndex = index[part];

      if (instrumentIndex != null) {
        noteColors[note] = colors.ofHand(
          instrumentIndex,
          held.hands[note] ?? NoteHandEnum.either,
        );
      }
    }

    return noteColors;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([heldNotesStore, songStore, sheetStore]),
      builder: (context, child) {
        final song = songStore.state;

        return InstrumentViewComponent(
          view: view,
          pianoStore: pianoStore,
          violinStore: violinStore,
          notes: heldNotesStore.state.notes,
          expectedNotes: switch (song) {
            PlayAlongStoreSuccessState() => song.expectedNotes,
            _ => const {},
          },
          wrongNotes: switch (song) {
            PlayAlongStoreSuccessState() => song.wrongNotes,
            _ => const {},
          },
          fingers: switch (song) {
            PlayAlongStoreSuccessState() when sheetStore.state.fingering =>
              song.expectedFingers,
            _ => const {},
          },
          noteColors: switch (song) {
            PlayAlongStoreSuccessState(song: final openSong) => _noteColors(
              context,
              openSong.instruments,
              heldNotesStore.state,
            ),
            _ => const {},
          },
          onNoteDown: onNoteDown,
          onNoteUp: onNoteUp,
          noteNames: noteNames,
          onMoveSpan: onMoveSpan,
          onShowSpanAround: onShowSpanAround,
        );
      },
    );
  }
}
