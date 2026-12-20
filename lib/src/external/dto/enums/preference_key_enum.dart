/// The names [PreferenceKeyEnum] saves under; renaming one loses players' data.
enum PreferenceKeyEnum {
  audioOutput('audio_output'),
  fingerings('fingerings'),
  fingeringRequest('fingering_request'),
  fingeringRetry('fingering_retry'),
  metronome('metronome'),
  midiShortcuts('midi_shortcuts'),
  pitchSettings('pitch_settings'),
  recentSongs('recent_songs'),
  songOpen('song_open'),
  scoreAttempts('score_attempts'),
  screenView('practice_view'),
  settings('settings'),
  songPlaces('song_places'),
  soundChoice('sound_choice'),
  soundFontPath('sound_font_path'),
  soundFontRecent('sound_font_recent'),
  soundFontFolder('sound_font_folder'),
  soundPresets('sound_presets'),
  soundPresetsBuiltIn('sound_presets_built_in'),
  soundPresetsRecent('sound_presets_recent');

  const PreferenceKeyEnum(this.key);

  final String key;
}
