import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/failures/song_place_failure.dart';
import '../../../domain/failures/fingering_failure.dart';
import '../../../domain/failures/midi_shortcut_failure.dart';
import '../../../domain/failures/sound_preset_failure.dart';
import '../../../domain/failures/audio_engine_failure.dart';
import '../../../domain/failures/audio_output_failure.dart';
import '../../../domain/failures/instrument_load_failure.dart';
import '../../../domain/failures/midi_input_failure.dart';
import '../../../domain/failures/song_failure.dart';
import '../../../domain/failures/sound_font_failure.dart';
import 'instrument_extensions.dart';

extension FailureL10n on Failure {
  String message(BuildContext context) {
    final l10n = context.l10n;
    return switch (this) {
      AudioEngineFailure() => l10n.could_not_start_the_audio,
      SoundFontFailure() =>
        l10n.could_not_read_the_soundfont_only_the_synth_piano,
      InstrumentLoadFailure(:final instrument) => l10n.could_not_load_x(
        instrument.label(context),
      ),
      AudioOutputsUnavailableFailure() => l10n.could_not_list_the_audio_outputs,
      AudioOutputFailure(:final output) => l10n.could_not_use_x(
        output?.name ?? l10n.system_default,
      ),
      MidiDevicesUnavailableFailure() => l10n.could_not_list_the_midi_devices,
      MidiDeviceFailure(:final device) => l10n.could_not_read_x(device.name),
      SongPickFailure() => l10n.could_not_open_the_file_dialog,
      RecentSongsFailure() => l10n.could_not_read_the_recent_songs,
      SelectionExportFailure() => l10n.could_not_export_the_loop,
      MidiShortcutFailure() => l10n.could_not_keep_the_midi_shortcuts,
      SoundPresetFailure() => l10n.could_not_keep_the_sound_presets,
      FingeringFailure() => l10n.could_not_keep_the_fingering,
      SongPlaceFailure() => l10n.could_not_keep_where_you_left_the_song,
      SongLoadFailure(:final path) => l10n.could_not_open_x(
        path.split(RegExp(r'[/\\]')).last,
      ),
      _ => '${l10n.unknown_error}: $this',
    };
  }
}
