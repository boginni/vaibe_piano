import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/midi_shortcuts/midi_shortcut_enum.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_entity.dart';
import '../../../domain/dto/entities/midi_shortcuts/midi_trigger_kind_enum.dart';
import '../../../domain/dto/entities/note_name_entity.dart';

extension MidiTriggerL10n on MidiTriggerEntity {
  /// QUIRK: keyboards count their sounds from 1, MIDI its programs from 0.
  String label(BuildContext context, List<String> noteNames) => switch (kind) {
    MidiTriggerKindEnum.note => NoteNameEntity(number).named(noteNames),
    MidiTriggerKindEnum.controller => context.l10n.controller_x(number),

    MidiTriggerKindEnum.program when bank == 0 => context.l10n.sound_button_x(
      number + 1,
    ),
    MidiTriggerKindEnum.program => context.l10n.sound_button_x_bank_y(
      number + 1,
      bank,
    ),
  };
}

extension MidiShortcutL10n on MidiShortcutEnum {
  String label(BuildContext context) => switch (this) {
    .startOver => context.l10n.start_the_song_over,
    .playback => context.l10n.playback_on_or_off,
    .pause => context.l10n.pause_or_go_on,
    .back => context.l10n.back_a_bar,
    .forward => context.l10n.forward_a_bar,
    .loopStart => context.l10n.loop_from_here,
    .loopEnd => context.l10n.loop_to_here,
    .clearLoop => context.l10n.clear_the_loop,
    .slower => context.l10n.slower_song,
    .faster => context.l10n.faster_song,
    .metronome => context.l10n.metronome_on_or_off,
  };
}
