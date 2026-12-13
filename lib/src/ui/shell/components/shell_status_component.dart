import 'package:flutter/material.dart';

import '../../input/components/held_notes_component.dart';
import '../../sound/components/sound_failure_component.dart';
import '../../sound/components/sound_loading_component.dart';
import '../../sound/controllers/sound_store.dart';
import '../controllers/held_notes_store.dart';

class ShellStatusComponent extends StatelessWidget {
  const ShellStatusComponent({
    super.key,
    required this.soundStore,
    required this.heldNotesStore,
    required this.noteNames,
  });

  final SoundStore soundStore;
  final HeldNotesStore heldNotesStore;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          ValueListenableBuilder(
            valueListenable: soundStore,
            builder: (context, state, child) {
              return switch (state) {
                SoundStoreInitialState() ||
                SoundStoreSuccessState(
                  failure: null,
                ) => const SizedBox.shrink(),
                SoundStoreLoadingState() => const SoundLoadingComponent(),
                SoundStoreFailureState(:final failure) ||
                SoundStoreSuccessState(
                  :final failure?,
                ) => SoundFailureComponent(
                  failure: failure,
                ),
              };
            },
          ),
          ValueListenableBuilder(
            valueListenable: heldNotesStore,
            builder: (context, held, child) {
              return HeldNotesComponent(
                noteNames: noteNames,
                notes: held.notes,
              );
            },
          ),
        ],
      ),
    );
  }
}
