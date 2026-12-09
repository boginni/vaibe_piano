import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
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

  static Map<int, Color> _noteColors(
    BuildContext context,
    List<ScoreInstrumentEntity> instruments,
    Map<int, String> parts,
  ) {
    if (parts.isEmpty) {
      return const {};
    }
    final colors = context.instrumentColors;
    final index = {
      for (final (i, instrument) in instruments.indexed) instrument.part: i,
    };
    return {
      for (final MapEntry(:key, :value) in parts.entries)
        if (index[value] case final i?) key: colors.of(i),
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([heldNotesStore, songStore, sheetStore]),
    builder: (context, child) {
      final song = songStore.state;
      return InstrumentViewComponent(
        view: view,
        pianoStore: pianoStore,
        violinStore: violinStore,
        notes: heldNotesStore.state.notes,
        expectedNotes: switch (song) {
          PlayAlongStoreReadyState() => song.expectedNotes,
          _ => const {},
        },
        wrongNotes: switch (song) {
          PlayAlongStoreReadyState() => song.wrongNotes,
          _ => const {},
        },
        fingers: switch (song) {
          PlayAlongStoreReadyState() when sheetStore.state.fingering =>
            song.expectedFingers,
          _ => const {},
        },
        noteColors: switch (song) {
          PlayAlongStoreReadyState(song: final open) => _noteColors(
            context,
            open.instruments,
            heldNotesStore.state.parts,
          ),
          _ => const {},
        },
        onNoteDown: onNoteDown,
        onNoteUp: onNoteUp,
        noteNames: noteNames,
      );
    },
  );
}
