// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.g.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get locale_name => 'English';

  @override
  String get locale => 'EN';

  @override
  String get vaibe_piano => 'Vaibe Piano';

  @override
  String get loading_instruments => 'Loading instruments…';

  @override
  String get play_your_midi_keyboard_or_your_computer_keyboard =>
      'Play your MIDI keyboard, click the keys, or use A–; on your computer keyboard (space is the sustain pedal, M the metronome).';

  @override
  String get no_midi_keyboard_found_plug_one_in =>
      'No MIDI keyboard found. Plug one in, it connects automatically.';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get system_default => 'System default';

  @override
  String get audio_output => 'Audio output';

  @override
  String get instrument => 'Instrument';

  @override
  String get sustain => 'Sustain';

  @override
  String get start_metronome_m => 'Start metronome (M)';

  @override
  String get stop_metronome_m => 'Stop metronome (M)';

  @override
  String get slower => 'Slower';

  @override
  String get faster => 'Faster';

  @override
  String x_bpm(int x) {
    return '$x BPM';
  }

  @override
  String x_4(int x) {
    return '$x/4';
  }

  @override
  String get click => 'Click';

  @override
  String get woodblock => 'Woodblock';

  @override
  String get cowbell => 'Cowbell';

  @override
  String get hi_hat => 'Hi-hat';

  @override
  String get drum_kit => 'Drum kit';

  @override
  String get volume => 'Volume';

  @override
  String volume_x(int x) {
    return 'Volume $x%';
  }

  @override
  String get cutoff => 'Cutoff';

  @override
  String get resonance => 'Resonance';

  @override
  String get attack => 'Attack';

  @override
  String get chorus => 'Chorus';

  @override
  String get delay => 'Delay';

  @override
  String get reverb => 'Reverb';

  @override
  String get modulation => 'Modulation';

  @override
  String get pitch_bend => 'Pitch bend';

  @override
  String get synth_piano => 'Synth piano';

  @override
  String get piano => 'Piano';

  @override
  String get chromatic_percussion => 'Chromatic percussion';

  @override
  String get organ => 'Organ';

  @override
  String get guitar => 'Guitar';

  @override
  String get bass => 'Bass';

  @override
  String get strings => 'Strings';

  @override
  String get ensemble => 'Ensemble';

  @override
  String get brass => 'Brass';

  @override
  String get reed => 'Reed';

  @override
  String get pipe => 'Pipe';

  @override
  String get synth_lead => 'Synth lead';

  @override
  String get synth_pad => 'Synth pad';

  @override
  String get synth_effects => 'Synth effects';

  @override
  String get ethnic => 'Ethnic';

  @override
  String get percussive => 'Percussive';

  @override
  String get sound_effects => 'Sound effects';

  @override
  String get drum_kits => 'Drum kits';

  @override
  String get built_in => 'Built-in';

  @override
  String get could_not_start_the_audio => 'Could not start the audio';

  @override
  String get could_not_read_the_soundfont_only_the_synth_piano =>
      'Could not read the SoundFont: only the synth piano is available.';

  @override
  String could_not_load_x(String x) {
    return 'Could not load $x';
  }

  @override
  String could_not_use_x(String x) {
    return 'Could not use $x';
  }

  @override
  String get could_not_list_the_audio_outputs =>
      'Could not list the audio outputs';

  @override
  String could_not_read_x(String x) {
    return 'Could not read $x';
  }

  @override
  String get could_not_list_the_midi_devices =>
      'Could not list the MIDI devices. Is alsa-utils installed?';

  @override
  String get unknown_error => 'Unknown error';

  @override
  String get open_a_song => 'Open a song';

  @override
  String get scores => 'Scores';

  @override
  String get your_parts => 'Your parts';

  @override
  String get start_over => 'Start over';

  @override
  String get close_the_song => 'Close the song';

  @override
  String get close => 'Close';

  @override
  String get you_played_it_all => 'You played it all!';

  @override
  String get every_part_is_hidden => 'Every part is hidden';

  @override
  String get could_not_open_the_file_dialog => 'Could not open the file dialog';

  @override
  String could_not_open_x(String x) {
    return 'Could not open $x';
  }
}
