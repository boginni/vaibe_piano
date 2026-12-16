import 'package:app_l10n/app_l10n.dart';
import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/failures/account_failure.dart';
import '../../../domain/failures/levels_failure.dart';
import '../../../domain/failures/score_attempts_failure.dart';
import '../../../domain/failures/sound_choice_failure.dart';
import '../../../domain/failures/song_place_failure.dart';
import 'auth_texts_extensions.dart';
import '../../../domain/failures/fingering_failure.dart';
import '../../../domain/failures/midi_shortcut_failure.dart';
import '../../../domain/failures/microphone_failure.dart';
import '../../../domain/failures/metronome_failure.dart';
import '../../../domain/failures/settings_failure.dart';
import '../../../domain/failures/screen_view_failure.dart';
import '../../../domain/failures/sound_preset_failure.dart';
import '../../../domain/failures/audio_engine_failure.dart';
import '../../../domain/failures/audio_output_failure.dart';
import '../../../domain/failures/sound_load_failure.dart';
import '../../../domain/failures/midi_input_failure.dart';
import '../../../domain/failures/song_failure.dart';
import '../../../domain/failures/app_info_failure.dart';
import '../../../domain/failures/local_files_failure.dart';
import '../../../domain/failures/open_with_failure.dart';
import '../../../domain/failures/sound_font_copy_failure.dart';
import '../../../domain/failures/sound_font_failure.dart';
import '../../../domain/failures/recommended_sound_fonts_failure.dart';
import '../../../domain/failures/browser_failure.dart';
import 'sound_extensions.dart';

extension FailureL10n on Failure {
  String message(BuildContext context) {
    final l10n = context.l10n;

    return switch (this) {
      AudioEngineFailure() => l10n.could_not_start_the_audio,
      AppInfoFailure() => l10n.could_not_read_the_version,
      LocalFilesFailure() => l10n.could_not_open_the_apps_folder,
      RecommendedSoundFontsFailure(isOffline: true) =>
        l10n.you_are_offline_the_recommended_soundfonts_come_from_the_internet,
      RecommendedSoundFontsFailure() =>
        l10n.could_not_get_the_recommended_soundfonts,
      BrowserFailure() => l10n.could_not_open_the_browser,
      SoundFontCopyFailure() =>
        l10n.could_not_copy_the_soundfont_to_the_apps_folder,
      SoundFontFailure() =>
        l10n.could_not_read_the_soundfont_only_the_synth_piano,
      SoundLoadFailure(:final sound) => l10n.could_not_load_x(
        sound.label(context),
      ),
      AudioOutputsUnavailableFailure() => l10n.could_not_list_the_audio_outputs,
      AudioOutputFailure(:final output) => l10n.could_not_use_x(
        output?.name ?? l10n.system_default,
      ),
      MidiDevicesUnavailableFailure() => l10n.could_not_list_the_midi_devices,
      OpenWithFailure() => l10n.could_not_take_the_file_given_to_the_app,
      MidiUnsupportedFailure() =>
        l10n.this_browser_cant_read_midi_keyboards_none_can_on_iphone_or_ipad,
      MidiAccessDeniedFailure() =>
        l10n.midi_devices_are_not_allowed_allow_them_to_play_a_midi_keyboard,
      MidiDeviceFailure(:final device) => l10n.could_not_read_x(device.name),
      SongPickFailure() => l10n.could_not_open_the_file_dialog,
      RecentSongsFailure() => l10n.could_not_read_the_recent_songs,
      SelectionExportFailure() => l10n.could_not_export_the_loop,
      MidiShortcutFailure() => l10n.could_not_keep_the_midi_shortcuts,
      ScreenViewFailure() => l10n.could_not_keep_the_layout,
      SettingsFailure() => l10n.could_not_keep_the_settings,
      MetronomeFailure() => l10n.could_not_keep_the_metronome,
      MicrophoneFailure(denied: true) =>
        l10n.the_app_may_not_use_the_microphone,
      MicrophoneFailure() => l10n.could_not_listen_to_the_microphone,
      SoundPresetFailure() => l10n.could_not_keep_the_sound_presets,
      FingeringFailure() => l10n.could_not_keep_the_fingering,
      LevelsFailure() => l10n.could_not_load_the_levels,
      ScoreAttemptsFailure() => l10n.could_not_keep_the_scores,
      SoundChoiceFailure() => l10n.could_not_keep_your_sound,
      SongPlaceFailure() => l10n.could_not_keep_where_you_left_the_song,
      SongLoadFailure(:final path) => l10n.could_not_open_x(
        path.split(RegExp(r'[/\\]')).last,
      ),
      AccountUnavailableFailure() => l10n.could_not_start_the_account,
      AuthFailure(:final reason) => context.authTexts.failure(reason),
      _ => '${l10n.unknown_error}: $this',
    };
  }
}
