import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/shell/screen_layout_enum.dart';
import '../../devices/controllers/microphone_input_store.dart';
import '../../devices/controllers/midi_input_store.dart';
import '../../input/components/held_notes_component.dart';
import '../../sound/components/sound_failure_component.dart';
import '../../sound/components/sound_loading_component.dart';
import '../../sound/controllers/sound_store.dart';
import '../controllers/held_notes_store.dart';
import '../controllers/shell_store.dart';

class ShellStatusComponent extends StatelessWidget {
  const ShellStatusComponent({
    super.key,
    required this.soundStore,
    required this.heldNotesStore,
    required this.midiInputStore,
    required this.microphoneInputStore,
    required this.shellStore,
    required this.computerKeyboard,
    required this.noteNames,
  });

  final SoundStore soundStore;
  final HeldNotesStore heldNotesStore;
  final MidiInputStore midiInputStore;
  final MicrophoneInputStore microphoneInputStore;
  final ShellStore shellStore;

  // Whether its keys play notes.
  final bool computerKeyboard;
  final List<String> noteNames;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          ValueListenableBuilder(
            valueListenable: soundStore,
            builder: (context, state, child) => switch (state) {
              SoundStoreInitialState() ||
              SoundStoreReadyState(failure: null) => const SizedBox.shrink(),
              SoundStoreLoadingState() => const SoundLoadingComponent(),
              SoundStoreFailureState(:final failure) ||
              SoundStoreReadyState(:final failure?) => SoundFailureComponent(
                failure: failure,
              ),
            },
          ),
          ListenableBuilder(
            listenable: Listenable.merge([
              heldNotesStore,
              midiInputStore,
              microphoneInputStore,
              shellStore,
            ]),
            builder: (context, child) => HeldNotesComponent(
              noteNames: noteNames,
              notes: heldNotesStore.state.notes,
              hints: [
                if (midiInputStore.status.connected case final device?)
                  l10n.play_on_x(device.name),
                if (microphoneInputStore.listening)
                  l10n.play_near_the_microphone,
                if (shellStore.view.layout != ScreenLayoutEnum.song)
                  shellStore.view.instrumentView.strings != null
                      ? l10n.click_the_strings_on_the_left
                      : l10n.click_the_keys_below,
                if (computerKeyboard) l10n.use_a_on_your_computer_keyboard,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
